import { createHash } from 'node:crypto';
import { mkdir, readFile, stat, writeFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const destination = path.join(root, 'build', 'templates', 'windows-launcher.exe');
try {
  if ((await stat(destination)).isFile()) process.exit(0);
} catch {}

const pkg = JSON.parse(await readFile(path.join(root, 'package.json'), 'utf8'));
const tag = `v${pkg.version}`;
const apiUrl = `https://api.github.com/repos/stacked-learning/sl-unity-course-wrapper/releases/tags/${tag}`;
const releaseResponse = await fetch(apiUrl, { headers:{ Accept:'application/vnd.github+json', 'User-Agent':'SL-Course-Wrapper-Maker-Build' } });
if (!releaseResponse.ok) throw new Error(`Could not read the ${tag} release to obtain the Windows launcher (${releaseResponse.status}).`);
const release = await releaseResponse.json();
const asset = release.assets?.find(item => item.name === 'windows-launcher.exe');
if (!asset?.browser_download_url) throw new Error(`The ${tag} release does not contain windows-launcher.exe.`);
const launcherResponse = await fetch(asset.browser_download_url, { redirect:'follow' });
if (!launcherResponse.ok) throw new Error(`Could not download windows-launcher.exe (${launcherResponse.status}).`);
const bytes = Buffer.from(await launcherResponse.arrayBuffer());
const expected = String(asset.digest || '').replace(/^sha256:/i, '').toLowerCase();
const actual = createHash('sha256').update(bytes).digest('hex');
if (expected && actual !== expected) throw new Error('The Windows launcher checksum did not match the release metadata.');
await mkdir(path.dirname(destination), { recursive:true });
await writeFile(destination, bytes);

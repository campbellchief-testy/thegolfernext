import { copyFile, mkdir } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const mobileDirectory = dirname(fileURLToPath(import.meta.url));
const rootDirectory = resolve(mobileDirectory, '..');
const sourceDirectory = resolve(rootDirectory, 'app');
const outputDirectory = resolve(mobileDirectory, 'www');
const webAssets = ['index.html', 'style.css', 'app.mjs', 'data.mjs', 'engine.mjs'];

await mkdir(outputDirectory, { recursive: true });
await Promise.all(webAssets.map((asset) =>
  copyFile(resolve(sourceDirectory, asset), resolve(outputDirectory, asset))));

console.log(`Copied ${webAssets.length} bundled web assets to mobile/www.`);

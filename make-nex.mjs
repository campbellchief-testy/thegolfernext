import { readFileSync, writeFileSync } from 'node:fs';

const [binaryPath, nexPath] = process.argv.slice(2);
const bankSize = 16 * 1024;
const code = readFileSync(binaryPath);
if (code.length === 0 || code.length > bankSize) {
  throw new Error('Game code must fit in the 16 KiB bank at $8000.');
}

// NEX V1.2 format: https://wiki.specnext.dev/NEX_file_format
const header = Buffer.alloc(512);
header.write('NextV1.2');
header[9] = 1; // One RAM bank in the file.
header.writeUInt16LE(0xfffe, 12); // Stack pointer in entry bank 0.
header.writeUInt16LE(0x8000, 14); // Entry point in bank 2.
header[18 + 2] = 1; // Bank 2 is mapped at $8000.

const bank = Buffer.alloc(bankSize);
code.copy(bank);
writeFileSync(nexPath, Buffer.concat([header, bank]));

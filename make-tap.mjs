import { readFileSync, writeFileSync } from 'node:fs';

const [binaryPath, tapPath] = process.argv.slice(2);
const origin = 32768;
const code = readFileSync(binaryPath);
if (code.length === 0 || code.length > 16384) {
  throw new Error('Game code must fit in the 16 KiB starting at address 32768.');
}

function word(value) {
  const bytes = Buffer.alloc(2);
  bytes.writeUInt16LE(value);
  return bytes;
}

function block(flag, payload) {
  const data = Buffer.concat([Buffer.from([flag]), payload]);
  const checksum = data.reduce((sum, byte) => sum ^ byte, 0);
  return Buffer.concat([word(data.length + 1), data, Buffer.from([checksum])]);
}

function header(type, name, length, parameter1, parameter2) {
  return block(0, Buffer.concat([
    Buffer.from([type]), Buffer.from(name.padEnd(10, ' ')),
    word(length), word(parameter1), word(parameter2),
  ]));
}

function number(value) {
  return Buffer.concat([Buffer.from(String(value)), Buffer.from([14, 0, 0]),
    word(value), Buffer.from([0])]);
}

function line(lineNumber, ...parts) {
  const body = Buffer.concat([...parts, Buffer.from([13])]);
  return Buffer.concat([Buffer.from([0, lineNumber]), word(body.length), body]);
}

const loader = Buffer.concat([
  line(10, Buffer.from([0xfd]), number(origin - 1)), // CLEAR 32767
  line(20, Buffer.from([0xef, 34, 34, 0xaf])),       // LOAD "" CODE
  line(30, Buffer.from([0xf9, 0xc0]), number(origin)), // RANDOMIZE USR 32768
]);

writeFileSync(tapPath, Buffer.concat([
  header(0, 'GOLFER', loader.length, 10, loader.length),
  block(255, loader),
  header(3, 'GOLF CODE', code.length, origin, 32768),
  block(255, code),
]));

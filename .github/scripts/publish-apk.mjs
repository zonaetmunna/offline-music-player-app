// Uploads the signed APK to Vercel Blob and refreshes latest.json, which the
// download page (site/) reads at runtime.
//
// Env: BLOB_READ_WRITE_TOKEN, APK_PATH, APK_VERSION, APK_VERSION_CODE,
//      GIT_COMMIT. @vercel/blob is installed outside the repo (see workflow),
//      so it is resolved from NODE_PATH via createRequire.
import { createHash } from 'node:crypto';
import { createReadStream } from 'node:fs';
import { readFile, stat } from 'node:fs/promises';
import { createRequire } from 'node:module';
import { basename, join } from 'node:path';

const require = createRequire(join(process.env.NODE_PATH ?? process.cwd(), 'noop.js'));
const { put } = require('@vercel/blob');

function required(name) {
  const value = process.env[name];
  if (!value) {
    console.error(`Missing environment variable ${name}`);
    process.exit(1);
  }
  return value;
}

async function sha256(path) {
  const hash = createHash('sha256');
  for await (const chunk of createReadStream(path)) hash.update(chunk);
  return hash.digest('hex');
}

async function main() {
  const token = required('BLOB_READ_WRITE_TOKEN');
  const apkPath = required('APK_PATH');
  const version = required('APK_VERSION');
  const versionCode = Number.parseInt(required('APK_VERSION_CODE'), 10);
  const commit = process.env.GIT_COMMIT ?? '';

  const fileName = basename(apkPath);
  const { size } = await stat(apkPath);
  const digest = await sha256(apkPath);

  console.log(`Uploading ${fileName} (${size} bytes, sha256 ${digest})`);
  const apk = await put(`releases/${fileName}`, await readFile(apkPath), {
    access: 'public',
    addRandomSuffix: false,
    allowOverwrite: true,
    multipart: true,
    contentType: 'application/vnd.android.package-archive',
    token,
  });

  const latest = {
    version,
    versionCode,
    url: apk.url,
    size,
    sha256: digest,
    minAndroid: '7.0',
    publishedAt: new Date().toISOString(),
    commit,
  };

  const manifest = await put('latest.json', JSON.stringify(latest, null, 2), {
    access: 'public',
    addRandomSuffix: false,
    allowOverwrite: true,
    contentType: 'application/json',
    cacheControlMaxAge: 60,
    token,
  });

  console.log(`APK:         ${apk.url}`);
  console.log(`latest.json: ${manifest.url}`);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});

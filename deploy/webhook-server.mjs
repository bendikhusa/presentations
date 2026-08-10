import { createServer } from 'node:http';
import { createHmac, timingSafeEqual } from 'node:crypto';
import { spawn } from 'node:child_process';
import { appendFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

const secret = process.env.WEBHOOK_SECRET;
const port = process.env.PORT || 3457;
const logFile = process.env.DEPLOY_LOG || '/home/bendik/deploy/presentations/deploy.log';

if (!secret) {
  console.error('WEBHOOK_SECRET is not set');
  process.exit(1);
}

const repoRoot = join(dirname(fileURLToPath(import.meta.url)), '..');

function verifySignature(body, signature) {
  if (!signature) return false;
  const expected = createHmac('sha256', secret).update(body).digest('hex');
  const a = Buffer.from(expected, 'utf8');
  const b = Buffer.from(signature, 'utf8');
  return a.length === b.length && timingSafeEqual(a, b);
}

function runDeploy() {
  const log = (msg) => {
    try {
      appendFileSync(logFile, msg);
    } catch (err) {
      console.error('failed to write deploy log:', err);
    }
  };

  const child = spawn('bash', ['scripts/deploy.sh'], { cwd: repoRoot });
  child.stdout.on('data', log);
  child.stderr.on('data', log);
  child.on('exit', (code) => log(`[deploy exited with code ${code}]\n`));
}

const server = createServer((req, res) => {
  if (req.method !== 'POST') {
    res.writeHead(404).end();
    return;
  }

  const chunks = [];
  req.on('data', (c) => chunks.push(c));
  req.on('end', () => {
    const body = Buffer.concat(chunks);
    const signature = req.headers['x-gitea-signature'];

    if (!verifySignature(body, signature)) {
      res.writeHead(401).end('invalid signature');
      return;
    }

    res.writeHead(202).end('deploy triggered');
    runDeploy();
  });
});

server.listen(port, '127.0.0.1', () => {
  console.log(`webhook listener on 127.0.0.1:${port}`);
});

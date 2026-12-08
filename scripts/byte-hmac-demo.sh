#!/usr/bin/env bash
# On-camera demo: HMAC over wire bytes vs what verifyWebhook builds from req.body.
set -euo pipefail
node -e "
const crypto = require('crypto');
const secret = 'synthetic-fixture-secret-for-ci-only';
const wire = '{\"number\":1,\"action\":\"opened\"}';
const afterParser = JSON.stringify({ action: 'opened', number: 1 });
console.log('Wire body (partner / test signer sends):', wire);
console.log('JSON.stringify(req.body) after express.json():', afterParser);
const signWire = crypto.createHmac('sha256', secret).update(wire).digest('hex');
const signParsed = crypto.createHmac('sha256', secret).update(afterParser).digest('hex');
console.log('HMAC wire:   ', signWire);
console.log('HMAC re-str:', signParsed);
console.log('Match:', signWire === signParsed);
"
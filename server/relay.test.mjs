import assert from 'node:assert/strict';
import { once } from 'node:events';
import { request } from 'node:http';
import { test } from 'node:test';
import { createRelayServer } from './relay.mjs';

const env = {
  BERSHAMA_RELAY_TOKEN: 'fixture-zO84VKpsRk9o6oMlcZORVhB8pzAW',
  OPENAI_API_KEY: 'fixture-provider-key',
  OPENAI_MODEL: 'fixture-model',
};
const valid = JSON.stringify({ question: 'Where is my order?', locale: 'en' });
const answer = 'افتح صفحة الطلبات.';

function providerAnswer(text = answer) {
  return Response.json({
    id: 'private-upstream-id',
    status: 'completed',
    output: [
      { type: 'reasoning', summary: [] },
      { type: 'message', role: 'assistant', status: 'completed', content: [
        { type: 'output_text', text, annotations: [] },
      ] },
    ],
  });
}

async function setup(t, { provider = () => providerAnswer(), ...options } = {}) {
  const calls = [];
  const server = createRelayServer({
    env,
    ...options,
    fetchImpl: async (...args) => {
      calls.push(args);
      return provider(...args);
    },
  });
  server.listen(0, '127.0.0.1');
  await once(server, 'listening');
  t.after(() => new Promise((resolve) => server.close(resolve)));

  // Exercise the HTTP boundary with no dependency other than the local relay.
  const send = (body = valid, { path = '/v1/assistant', method = 'POST', headers } = {}) =>
    new Promise((resolve, reject) => {
      const req = request({
        host: '127.0.0.1', port: server.address().port, path, method,
        headers: {
          authorization: `Bearer ${env.BERSHAMA_RELAY_TOKEN}`,
          'content-type': 'application/json',
          ...headers,
        },
      }, async (res) => {
        try {
          const chunks = [];
          for await (const chunk of res) chunks.push(chunk);
          const raw = Buffer.concat(chunks).toString();
          resolve({ status: res.statusCode, headers: res.headers, body: JSON.parse(raw) });
        } catch (error) {
          reject(error);
        }
      });
      req.on('error', reject);
      req.end(body);
    });
  return { calls, send };
}

test('requires separate valid environment credentials before starting', () => {
  for (const config of [
    {}, { ...env, BERSHAMA_RELAY_TOKEN: 'too-short' },
    { ...env, BERSHAMA_RELAY_TOKEN: ' '.repeat(32) },
    { ...env, OPENAI_API_KEY: env.BERSHAMA_RELAY_TOKEN },
    { ...env, OPENAI_API_KEY: '' }, { ...env, OPENAI_MODEL: ' ' },
  ]) {
    assert.throws(() => createRelayServer({ env: config, fetchImpl: () => assert.fail() }),
      /Invalid relay configuration/);
  }
});

test('only the exact POST endpoint accepts a single matching bearer token', async (t) => {
  const { calls, send } = await setup(t);
  for (const [options, status] of [
    [{ path: '/v1/assistant?extra=true' }, 404],
    [{ path: '/v1/assistant/' }, 404],
    [{ method: 'PUT' }, 405],
    [{ headers: { authorization: '' } }, 401],
    [{ headers: { authorization: 'Bearer not-the-token' } }, 401],
    [{ headers: { authorization: `Bearer ${env.BERSHAMA_RELAY_TOKEN.slice(1)}Z` } }, 401],
    [{ headers: { authorization: [
      `Bearer ${env.BERSHAMA_RELAY_TOKEN}`, 'Bearer another-token',
    ] } }, 401],
  ]) {
    const res = await send(valid, options);
    assert.equal(res.status, status);
    assert.deepEqual(Object.keys(res.body), ['error']);
    assert.equal(res.headers['cache-control'], 'no-store');
  }
  assert.equal(calls.length, 0);
});

test('rejects malformed JSON, invalid UTF-8, non-JSON media types and invalid shapes', async (t) => {
  const { calls, send } = await setup(t);
  for (const body of [
    '{', 'null', '[]', '{}', '{"question":"Hi"}',
    '{"question":1,"locale":"en"}',
    '{"question":" \\n ","locale":"ar"}',
    '{"question":"Hi","locale":"AR"}',
    '{"question":"Hi","locale":"en","role":"private-role"}',
    '{"question":"Hi","locale":"en","__proto__":{}}',
    '{"question":"\\ud800","locale":"en"}',
    JSON.stringify({ question: '😀'.repeat(501), locale: 'ar' }),
    JSON.stringify({ question: `my key: ${env.OPENAI_API_KEY}`, locale: 'en' }),
    Buffer.concat([Buffer.from('{"question":"'), Buffer.from([0xff]), Buffer.from('","locale":"en"}')]),
  ]) {
    const res = await send(body);
    assert.equal(res.status, 400);
    assert.deepEqual(res.body, { error: 'invalid_request' });
  }
  for (const headers of [
    { 'content-type': 'text/json' },
    { 'content-type': 'application/json; charset=iso-8859-1' },
    { 'content-type': ['application/json', 'text/plain'] },
    { 'content-encoding': 'gzip' },
  ]) {
    const res = await send(valid, { headers });
    assert.equal(res.status, 415);
    assert.deepEqual(res.body, { error: 'unsupported_media_type' });
  }
  assert.equal(calls.length, 0);
});

test('caps declared and chunked bodies before parsing', async (t) => {
  const { calls, send } = await setup(t);
  const body = '{'.repeat(8193);
  for (const headers of [
    { 'content-length': Buffer.byteLength(body) }, { 'transfer-encoding': 'chunked' },
  ]) {
    const res = await send(body, { headers });
    assert.equal(res.status, 413);
    assert.deepEqual(res.body, { error: 'payload_too_large' });
  }
  assert.equal(calls.length, 0);
});

test('sends just the trimmed question and static locale instructions to the fixed REST endpoint', async (t) => {
  const { calls, send } = await setup(t);
  const question = '😀'.repeat(500);
  const res = await send(JSON.stringify({ question: ` \t${question}  `, locale: 'ar' }), {
    headers: { 'content-type': 'Application/JSON; charset=UTF-8', 'x-account': 'private-account' },
  });
  assert.deepEqual([res.status, res.body], [200, { answer }]);
  assert.equal(res.headers['cache-control'], 'no-store');
  assert.equal(calls.length, 1);
  const [url, options] = calls[0];
  assert.equal(url, 'https://api.openai.com/v1/responses');
  assert.equal(options.method, 'POST');
  assert.equal(options.redirect, 'error');
  assert.deepEqual(options.headers, {
    authorization: `Bearer ${env.OPENAI_API_KEY}`, 'content-type': 'application/json',
  });
  const { instructions, ...payload } = JSON.parse(options.body);
  assert.deepEqual(payload, {
    model: env.OPENAI_MODEL, input: question, store: false, max_output_tokens: 512, tools: [],
  });
  assert.match(instructions, /reply in Arabic/i);
  assert.match(instructions, /medical advice/i);
  assert.match(instructions, /live stock/i);
  assert.doesNotMatch(options.body, /private-account|fixture-zO84/);
  const english = await send(JSON.stringify({ question: '?', locale: 'en' }));
  assert.equal(english.status, 200);
  assert.match(JSON.parse(calls[1][1].body).instructions, /reply in English/i);
});

test('enforces a shared rate limit without calling the provider for excess requests', async (t) => {
  const { calls, send } = await setup(t, { requestsPerMinute: 2 });
  assert.equal((await send('{')).status, 400);
  assert.equal((await send()).status, 200);
  assert.equal((await send()).status, 200);
  const rejected = await send();
  assert.equal(rejected.status, 429);
  assert.deepEqual(rejected.body, { error: 'rate_limited' });
  assert.ok(Number(rejected.headers['retry-after']) > 0);
  assert.equal(calls.length, 2);
});

test('rejects requests over the concurrent provider limit and releases capacity afterward', async (t) => {
  let start;
  let finish;
  const started = new Promise((resolve) => { start = resolve; });
  const gate = new Promise((resolve) => { finish = resolve; });
  const { calls, send } = await setup(t, {
    maxInFlight: 1,
    provider: async () => { start(); await gate; return providerAnswer(); },
  });
  const first = send();
  try {
    await Promise.race([started, first.then(() => assert.fail('provider was not reached'))]);
    assert.equal((await send()).status, 429);
    assert.equal(calls.length, 1);
  } finally {
    finish();
    await first;
  }
  assert.equal((await send()).status, 200);
  assert.equal(calls.length, 2);
});

test('provider failures, redirects, invalid output and timeouts return only a sanitized error', async (t) => {
  const privateDetail = 'secret upstream detail';
  const failures = [
    () => new Response(privateDetail, { status: 429 }),
    () => Response.redirect('https://example.invalid'),
    () => { throw new Error(privateDetail); },
    () => new Response(privateDetail),
    () => Response.json({ status: 'incomplete', output: [], output_text: privateDetail }),
    () => Response.json({ status: 'completed', output: [{ type: 'function_call', arguments: privateDetail }] }),
    () => providerAnswer('   '),
    () => providerAnswer(env.BERSHAMA_RELAY_TOKEN),
    () => new Response('x'.repeat(128 * 1024 + 1)),
    (_, { signal }) => new Promise((_, reject) => {
      signal.addEventListener('abort', () => reject(new Error(privateDetail)), { once: true });
    }),
    (_, { signal }) => new Response(new ReadableStream({
      start(controller) {
        signal.addEventListener('abort', () => controller.error(new Error(privateDetail)), { once: true });
      },
    })),
  ];
  const { calls, send } = await setup(t, {
    maxInFlight: 1, providerTimeoutMs: 50,
    provider: (...args) => failures.shift()(...args),
  });
  const count = failures.length;
  for (let i = 0; i < count; i++) {
    const res = await send();
    assert.equal(res.status, 502);
    assert.deepEqual(res.body, { error: 'provider_unavailable' });
  }
  assert.equal(calls.length, count);
});

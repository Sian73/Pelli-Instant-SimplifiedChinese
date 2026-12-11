import assert from 'node:assert/strict'

const base = 'http://127.0.0.1:3100'
async function request(path, body, status = 200) {
  const response = await fetch(base + path, {
    method: body ? 'POST' : 'GET',
    headers: body ? { 'Content-Type': 'application/json' } : {},
    body: body ? JSON.stringify(body) : undefined,
    redirect: 'manual',
  })
  assert.equal(response.status, status, path)
  return response.headers.get('content-type')?.includes('application/json')
    ? response.json()
    : response.text()
}

const device = 'a'.repeat(64)
const secondDevice = 'b'.repeat(64)
const checkout = await request('/api/cull/plus/checkout', {
  device, platform: 'windows', appVersion: '1.1.1-qa-smoke', lang: 'zh',
})
const checkoutUrl = new URL(checkout.url)
assert.equal(checkoutUrl.origin, 'http://localhost:3100')
await request(checkoutUrl.pathname + checkoutUrl.search)
const claim = { id: checkout.id, claimToken: checkout.claimToken }
assert.equal((await request('/api/cull/plus/claim', claim)).status, 'pending')
await request('/fake/pay?license=' + checkout.id, {}, 303)
const active = await request('/api/cull/plus/claim', claim)
assert.equal(active.status, 'active')
await request('/api/cull/plus/activate', { key: active.key, device: secondDevice }, 409)
assert.equal((await request('/api/cull/plus/release', { license: active.license })).ok, true)
const transferred = await request('/api/cull/plus/activate', { key: active.key, device: secondDevice })
assert.equal((await request('/api/cull/plus/verify', { license: transferred.license })).status, 'active')
const refund = await fetch(base + '/fake/license?id=' + checkout.id, {
  method: 'POST', body: new URLSearchParams({ action: 'refund' }), redirect: 'manual',
})
assert.equal(refund.status, 303)
assert.equal((await request('/api/cull/plus/verify', { license: transferred.license })).status, 'revoked')
const session = await request('/api/cull/auth/create-session', {
  deviceName: 'QA smoke', platform: 'windows', appVersion: '1.1.1-qa-smoke',
})
const consentUrl = new URL(session.authUrl)
assert.equal(consentUrl.origin, 'http://localhost:3100')
const consent = { sessionId: session.sessionId }
assert.equal((await request('/api/cull/auth/check-session', consent)).status, 'pending')
await request(consentUrl.pathname + consentUrl.search)
const approved = await fetch(base + '/cull/authorize/decide' + consentUrl.search, {
  method: 'POST', body: new URLSearchParams({ decision: 'approve', account: 'pro' }),
})
assert.equal(approved.status, 200)
const accountSession = await request('/api/cull/auth/check-session', consent)
assert.equal(accountSession.status, 'approved')
assert.equal(accountSession.account.plan, 'pro')
const changed = await fetch(base + '/fake/plan?account=pro', {
  method: 'POST', body: new URLSearchParams({ plan: 'ultra' }), redirect: 'manual',
})
assert.equal(changed.status, 303)
const account = await fetch(base + '/api/cull/me', {
  method: 'POST', headers: { Authorization: 'Bearer ' + accountSession.accessToken },
})
assert.equal((await account.json()).account.plan, 'ultra')
await fetch(base + '/fake/plan?account=pro', {
  method: 'POST', body: new URLSearchParams({ plan: 'pro' }), redirect: 'manual',
})
console.log('PASS: checkout, pending, payment, claim, device conflict, release, reactivation, refund, consent, sign-in and plan change')

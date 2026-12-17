const { test } = require('node:test');
const assert = require('node:assert/strict');
const vm = require('node:vm');
const source = require('node:fs').readFileSync('App/filters.js', 'utf8');

for (const [hostname, blocked, allowed] of [
  ['www.instagram.com', ['/reel/abc', '/reels/', '/user/reels/'], ['/direct/inbox/', '/stories/user/', '/p/123/']],
  ['m.youtube.com', ['/shorts', '/shorts/abc'], ['/watch', '/feed/subscriptions', '/shortstory']]
]) {
  for (const path of [...blocked, ...allowed]) {
    test(hostname + path, () => {
      let redirected = false;
      const location = {hostname, pathname: '/', replace(url) {
        assert.equal(url, '/');
        redirected = true;
      }};
      const history = {pushState() { location.pathname = path; }, replaceState() {}};
      const events = {addEventListener() {}};
      vm.runInNewContext(source, {location, history, document: events, window: events});
      history.pushState();
      assert.equal(redirected, blocked.includes(path));
    });
  }
}

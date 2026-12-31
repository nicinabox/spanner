import { describe, expect, it, vi } from 'vitest';

const secureFor = async (useSecureCookie: boolean, webUrl: string) => {
	vi.resetModules();
	vi.doMock('$app/env/private', () => ({
		CLIENT_SECRET: 'test-secret-long-enough-for-iron-session',
		USE_SECURE_COOKIE: useSecureCookie,
		WEB_URL: webUrl,
	}));
	const { sessionOptions } = await import('./session.ts');
	return sessionOptions.cookieOptions?.secure;
};

describe('session cookie', () => {
	it('is secure for an https web url regardless of the flag', async () => {
		expect(await secureFor(false, 'https://spanner.example.com')).toBe(true);
		expect(await secureFor(true, 'https://spanner.example.com')).toBe(true);
	});

	it('follows the flag for a plain http web url', async () => {
		expect(await secureFor(false, 'http://localhost:3000')).toBe(false);
		expect(await secureFor(true, 'http://localhost:3000')).toBe(true);
	});
});

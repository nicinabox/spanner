import { describe, expect, it, vi } from 'vitest';
import { fakeEvent, fakeLocals, mockFetch, mockFetchError } from '#lib/utils/test.ts';
import { load } from './+page.server';

vi.mock('$app/env/private', () => ({
	API_URL: 'http://test.api',
	CLIENT_SECRET: 'test-secret-long-enough-for-iron-session',
	USE_SECURE_COOKIE: true,
}));
vi.mock('$app/env', () => ({ browser: false }));

const locals = {
	...fakeLocals,
	session: { id: 7, authToken: 'test-token' },
} as App.Locals;

describe('logout', () => {
	it('deletes the api session and clears the cookie', async () => {
		const fetchSpy = mockFetch('');
		const deleteCookie = vi.fn();
		const event = fakeEvent(new FormData(), { locals, cookies: { delete: deleteCookie } });

		await expect(load(event as never)).rejects.toMatchObject({ status: 302 });
		expect(fetchSpy.mock.calls[0][0].toString()).toMatch(/\/sessions\/7$/);
		expect(fetchSpy.mock.calls[0][1]?.method).toBe('DELETE');
		expect(deleteCookie).toHaveBeenCalled();
	});

	it('still clears the cookie when the api call fails', async () => {
		mockFetchError(401, { error: 'unauthorized' });
		const deleteCookie = vi.fn();
		const event = fakeEvent(new FormData(), { locals, cookies: { delete: deleteCookie } });

		await expect(load(event as never)).rejects.toMatchObject({ status: 302 });
		expect(deleteCookie).toHaveBeenCalled();
	});
});

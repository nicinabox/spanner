import { afterEach, describe, expect, it, vi } from 'vitest';
import { mockFetch, mockFetchError } from '#lib/utils/test.ts';

vi.mock('$app/env/private', () => ({ API_URL: 'http://test.api' }));

import { POST } from './+server';

const post = (init: RequestInit = { method: 'POST' }) =>
	new Request('http://test/webhooks/postmark', {
		method: 'POST',
		headers: { authorization: 'Basic postmark:secret', 'content-type': 'application/json' },
		body: '{"Type":"HardBounce"}',
		...init,
	});

const run = () => POST({ request: post() } as never);

afterEach(() => {
	vi.restoreAllMocks();
});

describe('postmark webhook proxy', () => {
	it('forwards the body and credentials to the api', async () => {
		const fetchSpy = mockFetch('', 200);

		await run();

		const [url, init] = fetchSpy.mock.calls[0]!;
		expect(url.toString()).toBe('http://test.api/webhooks/postmark');
		expect(init?.method).toBe('POST');
		expect(init?.body).toBe('{"Type":"HardBounce"}');
		expect(new Headers(init?.headers).get('authorization')).toBe('Basic postmark:secret');
		expect(new Headers(init?.headers).get('content-type')).toBe('application/json');
	});

	it('passes the api status through', async () => {
		mockFetchError(401, { error: 'unauthorized' });

		const response = await run();

		expect(response.status).toBe(401);
	});

	it('answers 200 when the api accepts the event', async () => {
		mockFetch('', 200);

		const response = await run();

		expect(response.status).toBe(200);
	});
});

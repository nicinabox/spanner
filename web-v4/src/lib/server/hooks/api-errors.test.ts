import { describe, expect, it, vi } from 'vitest';
import { HTTPError } from '#lib/data/client.ts';
import { createApiErrorHandler } from './api-errors.ts';

const run = async (error: unknown) => {
	const handle = createApiErrorHandler();
	const resolve = vi.fn().mockRejectedValue(error);

	return handle({ event: {} as never, resolve } as never);
};

describe('createApiErrorHandler', () => {
	it('sends a rejected api token back to the home page', async () => {
		const error = new HTTPError(new Response('', { status: 401 }), 'unauthorized');

		await expect(run(error)).rejects.toMatchObject({ status: 307, location: '/' });
	});

	it('leaves other errors alone', async () => {
		await expect(run(new Error('boom'))).rejects.toThrow('boom');
	});

	it('returns the response untouched on success', async () => {
		const handle = createApiErrorHandler();
		const response = new Response('ok');
		const resolve = vi.fn().mockResolvedValue(response);

		await expect(handle({ event: {} as never, resolve } as never)).resolves.toBe(response);
	});
});

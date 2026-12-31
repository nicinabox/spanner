import { afterEach, describe, expect, it, vi } from 'vitest';
import { load } from './+page.server';

vi.mock('$app/env/private', () => ({ API_URL: 'http://test.api' }));
vi.mock('$app/env', () => ({ browser: false }));

const event = { params: { token: 'share-token' } };

const respond = (status: number, body: unknown) => {
	vi.spyOn(globalThis, 'fetch').mockImplementation(
		async () => new Response(JSON.stringify(body), { status }),
	);
};

afterEach(() => {
	vi.unstubAllGlobals();
	vi.restoreAllMocks();
});

describe('shared vehicle page', () => {
	it('renders the shared vehicle', async () => {
		respond(200, { id: 1, name: 'Mazda' });

		const data = (await load(event as never)) as { vehicle: { id: number; name: string } };

		expect(data.vehicle).toMatchObject({ id: 1, name: 'Mazda' });
	});

	it('returns 404 when the share is no longer available', async () => {
		respond(401, { error: 'Bad credentials' });

		await expect(load(event as never)).rejects.toMatchObject({ status: 404 });
	});
});

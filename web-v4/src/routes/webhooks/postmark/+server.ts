import type { RequestHandler } from './$types';
import { API_URL } from '$app/env/private';

export const POST: RequestHandler = async ({ request }) => {
	const response = await fetch(`${API_URL}/webhooks/postmark`, {
		method: 'POST',
		headers: {
			'content-type': request.headers.get('content-type') ?? 'application/json',
			authorization: request.headers.get('authorization') ?? '',
		},
		body: await request.text(),
	});

	return new Response(null, { status: response.status });
};

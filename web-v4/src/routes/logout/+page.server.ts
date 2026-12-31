import { redirect } from '@sveltejs/kit';
import type { PageServerLoad } from './$types';
import { request } from '#lib/data/server.ts';
import { safeAsync } from '#lib/utils/async.ts';
import { sessionOptions } from '#lib/utils/session.ts';

export const load: PageServerLoad = async ({ cookies, locals }) => {
	const { authToken, session } = locals;

	if (authToken && session?.id) {
		await safeAsync(request(`/sessions/${session.id}`, { method: 'DELETE', authToken }));
	}

	cookies.delete(sessionOptions.cookieName, {
		path: '/',
		...sessionOptions.cookieOptions,
	});

	throw redirect(302, '/');
};

import { redirect } from '@sveltejs/kit';
import type { Handle } from '@sveltejs/kit/hooks';
import { HTTPError } from '#lib/data/client.ts';

export const createApiErrorHandler =
	(): Handle =>
	async ({ event, resolve }) => {
		try {
			return await resolve(event);
		} catch (error) {
			if (error instanceof HTTPError && error.status === 401) {
				throw redirect(307, '/');
			}

			throw error;
		}
	};

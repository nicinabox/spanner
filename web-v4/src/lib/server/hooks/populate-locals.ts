import type { Handle } from '@sveltejs/kit/hooks';
import { isMobileUserAgent } from '#lib/utils/device.ts';

const clientAddress = (event: Parameters<Handle>[0]['event']): string | undefined => {
	try {
		return event.getClientAddress();
	} catch {
		return undefined;
	}
};

export const createPopulateLocals =
	(): Handle =>
	async ({ event, resolve }) => {
		const session = event.locals.session;
		event.locals.webUrl = event.url.origin;
		event.locals.clientIp = clientAddress(event);
		event.locals.authToken = session?.authToken;
		event.locals.isMobile = isMobileUserAgent(event.request.headers.get('user-agent') ?? '');
		return resolve(event);
	};

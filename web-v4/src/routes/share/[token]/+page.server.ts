import { getSharedVehicle, getSharedVehicleHistory } from '#lib/data/share.ts';
import { error } from '@sveltejs/kit';
import { safeAsync } from '#lib/utils/async.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params }) => {
	const [vehicle, history] = await Promise.all([
		safeAsync(getSharedVehicle(params.token)),
		safeAsync(getSharedVehicleHistory(params.token)),
	]);

	if (!vehicle[0]) {
		error(404, 'Vehicle not found');
	}

	return { vehicle: vehicle[0], history: history[0] ?? [] };
};

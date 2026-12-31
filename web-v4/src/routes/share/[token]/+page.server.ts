import { getSharedVehicle, getSharedVehicleHistory } from '#lib/data/share.ts';
import { error } from '@sveltejs/kit';
import { fulfilled } from '#lib/utils/async.ts';
import type { PageServerLoad } from './$types';

export const load: PageServerLoad = async ({ params }) => {
	const [vehicle, history] = await fulfilled([
		getSharedVehicle(params.token),
		getSharedVehicleHistory(params.token),
	]);

	if (!vehicle) {
		error(404, 'Vehicle not found');
	}

	return { vehicle, history: history ?? [] };
};

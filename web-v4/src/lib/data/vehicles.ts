import { request } from './server';
import type { RequestOpts } from './types';
import type { Reminder } from './reminders';
import type { ServiceSchedule } from './serviceSchedules';

export type DistanceUnit = 'mi' | 'km' | 'hr' | 'nmi';

export type VehicleSortStrategy = 'created_at' | 'name' | 'reminders' | 'mileage' | 'mileage_rate';

export type Sortable = [VehicleSortStrategy, Order];

export type Order = 'asc' | 'desc';

export interface VehiclePreferences {
	enableSharing?: boolean;
	enableCost?: boolean;
	sendReminderEmails?: boolean;
	sendPromptForRecords?: boolean;
	showMileageAdjustmentRecords?: boolean;
}

export interface Vehicle {
	id: number;
	name: string;
	vin: string | null;
	notes: string;
	position: number | null;
	enableCost: boolean;
	distanceUnit: DistanceUnit;
	retired: boolean;
	createdAt: string;
	milesPerDay: number | null;
	milesPerYear: number | null;
	estimatedMileage: number;
	squishVin: string | null;
	color: string | null;
	preferences: VehiclePreferences;
	shareToken?: string | null;
	reminders: Reminder[];
	serviceSchedules: ServiceSchedule[];
}

export interface VehicleCreateData {
	name: string;
	vin?: string;
	notes?: string;
	position?: number;
	enableCost?: boolean;
	distanceUnit?: DistanceUnit;
	retired?: boolean;
	color?: string;
	preferences?: VehiclePreferences;
}

export type VehicleUpdateData = Partial<VehicleCreateData>;

export const getAllVehicles = async (opts: RequestOpts) => {
	return request<Vehicle[]>('/vehicles', opts);
};

export const getVehicle = async (id: number | string, opts: RequestOpts) => {
	return request<Vehicle>(`/vehicles/${id}`, opts);
};

export const createVehicle = async (data: VehicleCreateData, opts: RequestOpts) => {
	return request<Vehicle>('/vehicles', {
		...opts,
		method: 'POST',
		json: data,
	});
};

export const updateVehicle = async (
	id: number | string,
	data: VehicleUpdateData,
	opts: RequestOpts,
) => {
	return request<Vehicle>(`/vehicles/${id}`, {
		...opts,
		method: 'PUT',
		json: data,
	});
};

export const deleteVehicle = async (id: number | string, opts: RequestOpts) => {
	return request<void>(`/vehicles/${id}`, {
		...opts,
		method: 'DELETE',
	});
};

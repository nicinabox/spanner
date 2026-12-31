import { describe, expect, it } from 'vitest';
import { fulfilled } from './async.ts';

describe('fulfilled', () => {
	it('keeps fulfilled values and nulls the rejected ones', async () => {
		const results = await fulfilled([
			Promise.resolve(1),
			Promise.reject(new Error('nope')),
			Promise.resolve(3),
		]);

		expect(results).toEqual([1, null, 3]);
	});

	it('keeps a different type per position', async () => {
		const [count, label] = await fulfilled([Promise.resolve(2), Promise.resolve('two')]);

		expect(count).toBe(2);
		expect(label).toBe('two');
	});

	it('nulls only the rejected position', async () => {
		const [count, label] = await fulfilled([Promise.resolve(2), Promise.reject(new Error('nope'))]);

		expect(count).toBe(2);
		expect(label).toBeNull();
	});

	it('returns an empty array for no promises', async () => {
		expect(await fulfilled([])).toEqual([]);
	});
});

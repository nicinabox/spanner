import { describe, expect, it } from 'vitest';
import { fulfilled } from './async.ts';

describe('fulfilled', () => {
	it('keeps fulfilled values and drops the rejected ones', async () => {
		const [first, second, third] = await fulfilled([
			Promise.resolve(1),
			Promise.reject(new Error('nope')),
			Promise.resolve(3),
		]);

		expect(first).toBe(1);
		expect(second).toBeUndefined();
		expect(third).toBe(3);
	});

	it('keeps a different type per position', async () => {
		const [count, label] = await fulfilled([Promise.resolve(2), Promise.resolve('two')]);

		expect(count).toBe(2);
		expect(label).toBe('two');
	});

	it('drops only the rejected position', async () => {
		const [count, label] = await fulfilled([Promise.resolve(2), Promise.reject(new Error('nope'))]);

		expect(count).toBe(2);
		expect(label).toBeUndefined();
	});

	it('allows destructuring defaults', async () => {
		const [count = 0, label = 'none'] = await fulfilled([
			Promise.reject(new Error('nope')),
			Promise.reject(new Error('nope')),
		]);

		expect(count).toBe(0);
		expect(label).toBe('none');
	});

	it('returns an empty array for no promises', async () => {
		expect(await fulfilled([])).toEqual([]);
	});
});

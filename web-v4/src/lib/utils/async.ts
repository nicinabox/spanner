export async function safeAsync<T, E extends Error = Error>(
	promise: Promise<T>,
): Promise<[T | null, E | null]> {
	try {
		const data = await promise;
		return [data, null];
	} catch (err) {
		const error = err instanceof Error ? err : new Error(String(err));
		return [null, error as E];
	}
}

export async function fulfilled<T extends readonly Promise<unknown>[]>(
	promises: [...T],
): Promise<{ [K in keyof T]: Awaited<T[K]> | undefined }> {
	const results = await Promise.allSettled(promises);

	return results.map((result) => (result.status === 'fulfilled' ? result.value : undefined)) as {
		[K in keyof T]: Awaited<T[K]> | undefined;
	};
}

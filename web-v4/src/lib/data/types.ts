export type Transport = (input: RequestInfo, init?: RequestInit) => Promise<Response>;

export interface FetcherConfig {
	baseURI?: string;
	authHeaderValue?: (token: string | undefined) => string | undefined;
	headers?: Record<string, string>;
	throwOnHTTPErrors?: boolean;
}

export interface RequestContext {
	authToken?: string;
	webUrl?: string;
	clientIp?: string;
	json?: Record<string, any>;
	params?: Record<string, string | number | boolean | undefined | null>;
}

export type RequestOpts = RequestInit & RequestContext;

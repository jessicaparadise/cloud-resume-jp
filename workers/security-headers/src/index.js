// Headers we ADD to every response
const SECURITY_HEADERS = {
  "X-Frame-Options": "DENY",
  "Referrer-Policy": "strict-origin-when-cross-origin",
  "Permissions-Policy": "camera=(), microphone=(), geolocation=(), payment=()",
  // Report-Only = the browser WARNS about violations but doesn't block anything yet
  "Content-Security-Policy-Report-Only":
    "default-src 'self'; img-src 'self' data:; frame-ancestors 'none'; base-uri 'self'; form-action 'self'",
};

// Headers we REMOVE because they reveal the backend (S3 + CloudFront)
const HEADERS_TO_REMOVE = [
  "x-amz-server-side-encryption",
  "x-amz-version-id",
  "x-amz-cf-id",
  "x-amz-cf-pop",
  "x-cache",
  "via",
];

export default {
  async fetch(request, env, ctx) {
    // When testing on your laptop, the URL is localhost, so point it at the real site
    const url = new URL(request.url);
    if (!url.hostname.endsWith("jessicaparadise.com")) {
      url.protocol = "https:";
      url.hostname = "jessicaparadise.com";
      url.port = "";
    }

    // 1. Get the page from the origin (CloudFront)
    const originResponse = await fetch(new Request(url, request));

    // 2. Make an editable copy (responses from fetch are read-only)
    const response = new Response(originResponse.body, originResponse);

    // 3. Add the security headers
    for (const [name, value] of Object.entries(SECURITY_HEADERS)) {
      response.headers.set(name, value);
    }

    // 4. Remove the backend-revealing headers
    for (const name of HEADERS_TO_REMOVE) {
      response.headers.delete(name);
    }

    return response;
  },
};

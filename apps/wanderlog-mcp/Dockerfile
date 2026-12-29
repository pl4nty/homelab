# not slim, which has no git
FROM --platform=$BUILDPLATFORM node:22.24.0@sha256:9e8b1147e80ab337b0f2f41bfac690fea276ca07260da6131096cee403152d63 AS source
WORKDIR /app
COPY --from=src . .
COPY wanderlog-mcp.patch .
# get_trip: answer cold reads from REST instead of waiting for the WebSocket, and include bookings in the day view
# fails the build when an upstream change conflicts: rebase the patch, or drop it once upstream has the fix
RUN git apply wanderlog-mcp.patch
RUN npm ci

# opt-in: docker build --target test
FROM source AS test
RUN npm test

FROM source AS build
RUN npm run build

# from here on, the same as upstream's Dockerfile
FROM node:22.24.0-slim@sha256:c88745c2d38bc82ba20d2bdfdb18423b1d2b8968dbcfc6dbae140044ed14b31e
WORKDIR /app
COPY --from=source /app/package.json /app/package-lock.json ./
RUN npm ci --omit=dev
COPY --from=build /app/dist dist/
EXPOSE 3000
CMD ["node", "dist/http.js"]

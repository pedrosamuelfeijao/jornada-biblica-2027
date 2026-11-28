FROM node:22-alpine AS build
WORKDIR /app
COPY index.html app.js logic.mjs plan.js config.js test.mjs plan.json ./
RUN node test.mjs && node --input-type=module --check < app.js
ARG SUPABASE_URL=""
ARG SUPABASE_PUBLISHABLE_KEY=""
RUN node -e 'const fs=require("fs");const u=process.env.SUPABASE_URL||"",k=process.env.SUPABASE_PUBLISHABLE_KEY||"";if(Boolean(u)!==Boolean(k))throw Error("Configure ambas as variáveis públicas Supabase");if(u&&!/^https:\/\//.test(u))throw Error("A URL deve usar HTTPS");if(k.startsWith("sb_secret_"))throw Error("Use somente chave pública");if(k.split(".").length===3&&JSON.parse(Buffer.from(k.split(".")[1],"base64url")).role!=="anon")throw Error("Use somente chave anon");fs.writeFileSync("config.js","const CONFIG="+JSON.stringify({supabaseUrl:u,supabaseKey:k})+";\n")'
FROM nginx:1.28-alpine
COPY --from=build /app/index.html /app/app.js /app/logic.mjs /app/plan.js /app/config.js /usr/share/nginx/html/
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 CMD wget -q -O /dev/null http://127.0.0.1/health || exit 1

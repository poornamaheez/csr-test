# -------- Build Stage --------
FROM node:18-alpine AS build

WORKDIR /app

COPY package*.json ./
RUN npm ci

COPY . .
RUN npx ng build --configuration production


# -------- Runtime Stage --------
FROM httpd:2.4-alpine

# Enable mod_rewrite (already available, just ensure AllowOverride works)
RUN sed -i 's/AllowOverride None/AllowOverride All/g' /usr/local/apache2/conf/httpd.conf

# Copy Angular build
COPY --from=build /app/dist/csr-test/browser/ /usr/local/apache2/htdocs/

# Copy .htaccess for Angular routing
COPY .htaccess /usr/local/apache2/htdocs/

EXPOSE 80
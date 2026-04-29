# ============================================
# Dockerfile del Frontend
# ============================================
# Nginx sirve los archivos estáticos HTML y hace proxy reverso de /api al backend.

FROM nginx:1.27-alpine

# Eliminar la configuración por defecto de nginx
RUN rm /etc/nginx/conf.d/default.conf

# Copiar nuestra configuración personalizada de nginx
COPY nginx.conf /etc/nginx/conf.d/

# Copiar archivos estáticos
COPY static/ /usr/share/nginx/html/

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

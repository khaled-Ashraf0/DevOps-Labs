from nginx:alpine
run docker run --rm nginx:alpine cat /etc/nginx/conf.d/default.conf
copy COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY html/ /usr/share/nginx/html/
Expose 9090

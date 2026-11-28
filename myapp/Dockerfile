# Build SeniorApp v1
FROM httpd:2.4.65

# Install required packages and depends
RUN apt update
RUN apt install nano iputils-ping curl -y

# Copy App files
COPY index.html myapp.png /usr/local/apache2/htdocs

# Allow app ports
EXPOSE 80
EXPOSE 23/udp

# Set Env variables
ENV VAR1=123
ENV VAR2=456

# Set new work dir
RUN mkdir /home/seniorapp
WORKDIR /home/seniorapp

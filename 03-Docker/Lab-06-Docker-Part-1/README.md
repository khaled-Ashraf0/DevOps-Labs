# Lab 06: Docker Part 1 – Getting Started

This lab documents the ten Docker tasks from the student handout: image management, container lifecycle, logs, commands inside a container, port mapping, file copying, resource monitoring, and cleanup.

## Environment

- Docker Engine and Docker CLI
- Apache image: httpd:2.4
- Container name: my-web
- Host port: 8080
- Container port: 80

Run the commands from a working directory where you want to keep the custom index.html file.

## Task 1: Pull the Apache Image

~~~bash
docker pull httpd:2.4
docker images
~~~

The image was also pulled automatically when the container was first run in Task 2.


## Task 2: Run Apache in Detached Mode

~~~bash
docker run -d --name my-web -p 8080:80 httpd:2.4
docker ps
~~~

Open http://localhost:8080 to view the default Apache page.

![Tasks 1–2: Apache image downloaded and container launched](Screenshots/task-01.jpg)


## Task 3: View and Follow Container Logs

Show only the latest 20 lines:

~~~bash
docker logs --tail 20 my-web
~~~

Follow the logs in real time and include timestamps:

~~~bash
docker logs -f --timestamps my-web
~~~

Press Ctrl+C to stop following the logs. This does not stop the container.

![Task 3: Last 20 container log lines](Screenshots/task-02.jpg)

![Task 3: Live logs with timestamps](Screenshots/task-03.jpg)


> Apache may print an AH00558 ServerName warning in the logs. It is a warning and does not prevent the web server from running.

## Task 4: Run a Command Inside the Container

List the files in Apache's default document directory without opening an interactive shell:

~~~bash
docker exec my-web ls /usr/local/apache2/htdocs
~~~

The default index.html file should be listed.

![Task 4: Listing Apache document-root files](Screenshots/task-04.jpg)


## Task 5: Inspect the Container IP and Port Mapping

Inspect the full container configuration:

~~~bash
docker inspect my-web
~~~

Show the IP address and published ports in a compact format:

~~~bash
docker inspect -f 'IP: {{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}} | Ports: {{json .NetworkSettings.Ports}}' my-web
~~~

Test the page from the host:

~~~bash
curl http://localhost:8080
~~~

The expected response is the default Apache HTML page, including the text "It works!".

![Task 5: Container IP, port mapping, and HTTP response](Screenshots/task-05.jpg)


## Task 6: Create and Copy a Custom HTML Page

Create index.html on the host:

~~~bash
cat > index.html <<'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>Senior Academy</title>
</head>
<body>
    <h1>Welcome to Senior Academy!</h1>
    <p>My first custom Docker web page.</p>
</body>
</html>
EOF
~~~

Copy it into Apache's document root:

~~~bash
docker cp index.html my-web:/usr/local/apache2/htdocs/index.html
~~~

Verify the custom page:

~~~bash
curl http://localhost:8080
~~~

The same HTML source is included as index.html in this folder.

## Task 7: Monitor CPU and Memory Usage

~~~bash
docker stats my-web
~~~

Press Ctrl+C to exit the live statistics view.

![Task 7: Live CPU and memory statistics](Screenshots/task-07.jpg)


## Task 8: Stop the Container and List All Containers

~~~bash
docker stop my-web
docker ps -a
~~~

The my-web container should appear with an Exited status.

![Task 8: Stopped container shown by docker ps -a](Screenshots/task-08.jpg)


## Task 9: Run Two More Apache Containers and Clean Up This Lab

Start two additional containers:

~~~bash
docker run -d --name web-2 httpd:2.4
docker run -d --name web-3 httpd:2.4
~~~

The handout asks to delete all containers on the machine with one command. Because other Docker Compose labs were still running on this machine, cleanup was intentionally scoped to the three containers created for this exercise:

~~~bash
docker rm -f my-web web-2 web-3
~~~

This removes only these three containers. It does not delete images, volumes, networks, or containers belonging to other labs.

![Tasks 9–10: Selected containers removed and httpd:2.4 tag deleted](Screenshots/task-09-10.jpg)


## Task 10: Remove the Apache Image Tag and Verify

~~~bash
docker rmi httpd:2.4
docker images
~~~

The httpd:2.4 tag was successfully removed. Other tags such as httpd:alpine, httpd:latest, or httpd:2.4-alpine are separate image tags and may remain.

## Verification Summary

- [x] Apache httpd:2.4 image pulled.
- [x] my-web started in detached mode with host port 8080 mapped to container port 80.
- [x] Container logs displayed and followed with timestamps.
- [x] Files listed inside the container.
- [x] Container IP and published port inspected; HTTP endpoint tested with curl.
- [x] Custom HTML page created and copied into the container.
- [x] Live CPU and memory usage inspected.
- [x] my-web stopped and listed with docker ps -a.
- [x] Two additional Apache containers run; only this lab's three containers removed to preserve other running projects.
- [x] The httpd:2.4 image tag removed and checked with docker images.

## What I Learned

- Pulling and listing Docker images.
- Starting and stopping containers in detached mode.
- Reading and following timestamped container logs.
- Executing commands inside a running container.
- Inspecting container networking and published ports.
- Copying files between the host and a container.
- Monitoring container CPU and memory usage.
- Removing selected containers and image tags without affecting other Docker projects.

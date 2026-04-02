# 개발 워크스테이션 구축

## 목차
1. [프로젝트 개요](#1-프로젝트-개요)
2. [실행 환경](#2-실행-환경)
3. [수행 항목 체크리스트](#3-수행-항목-체크리스트)
4. [터미널 조작 로그](#4-터미널-조작-로그)
5. [권한 실습](#5-권한-실습)
6. [Docker 설치 및 기본 점검](#6-docker-설치-및-기본-점검)
7. [Docker 기본 운영 명령](#7-docker-기본-운영-명령)
8. [컨테이너 실행 실습](#8-컨테이너-실행-실습)
9. [커스텀 이미지 제작 (Dockerfile)](#9-커스텀-이미지-제작-dockerfile)
10. [포트 매핑 및 접속 증거](#10-포트-매핑-및-접속-증거)
11. [Docker 볼륨 영속성 검증](#11-docker-볼륨-영속성-검증)
12. [Git 설정 및 GitHub 연동](#12-git-설정-및-github-연동)
13. [트러블슈팅](#13-트러블슈팅)


## 1. 프로젝트 개요

이 프로젝트는 개발 워크스테이션 구축 미션의 결과물이다.

터미널(CLI), Docker(컨테이너), Git/GitHub(버전 관리)를 직접 세팅하고 검증하는 과정을 기록한다.

**주요 목표:**
- 터미널로 디렉토리·권한을 직접 조작한다.
- OrbStack 기반 Docker 환경에서 컨테이너를 실행·관리한다.
- nginx 베이스 이미지를 커스터마이징한 Dockerfile을 작성하고 빌드한다.
- 포트 매핑, 바인드 마운트, Docker 볼륨을 통해 네트워크·스토리지 연결 방식을 검증한다.
- Git 설정과 GitHub 연동을 완료하고 저장소에 결과를 기록한다.

**프로젝트 구조:**
```
codyssey1/
├── app/
│   └── index.html       # 커스텀 웹서버 콘텐츠
├── Dockerfile            # nginx 기반 커스텀 이미지
├── nginx.conf            # nginx 설정 (charset utf-8)
└── README.md             # 기술 문서 (이 파일)
```

## 2. 실행 환경

| 항목 | 내용 | 확인 명령어 |
|------|------|-------------|
| OS | macOS (Darwin 25.3.0) | `uname -a` |
| Shell | zsh | `echo $SHELL` |
| Terminal | macOS 기본 터미널 / VSCode 통합 터미널 | - |
| Docker | 28.5.2 | `docker --version` |
| Docker Context | OrbStack | `docker info \| grep Context` |
| Docker Compose | v2.40.3 | `docker compose version` |
| Git | 2.50.1 (Apple Git-155) | `git --version` |
| Git user.name | whitecy01 | `git config user.name` |
| Git user.email | whitecy01@naver.com | `git config user.email` |

### 확인 명령어 실행 결과

```bash
$ uname -a
Darwin jeongjaeyun 25.3.0 Darwin Kernel Version 25.3.0 ... arm64

$ echo $SHELL
/bin/zsh

$ docker --version
Docker version 28.5.2, build ecc6942

$ docker info | grep Context
 Context:    orbstack

$ docker compose version
Docker Compose version v2.40.3

$ git --version
git version 2.50.1 (Apple Git-155)

$ git config user.name
whitecy01

$ git config user.email
whitecy01@naver.com
```


## 3. 수행 항목 체크리스트

| 항목 | 상태 |
|------|------|
| 터미널 기본 조작 (pwd, ls, mkdir, cp, mv, rm 등) | [x] |
| 파일/디렉토리 권한 확인 및 변경 (chmod) | [x] |
| Docker 설치 확인 (docker --version, docker info) | [x] |
| Docker 기본 운영 (images, ps, logs, stats) | [x] |
| hello-world 컨테이너 실행 | [x] |
| ubuntu 컨테이너 실행 및 내부 진입 | [x] |
| Dockerfile 작성 및 커스텀 이미지 빌드 | [x] |
| 포트 매핑으로 브라우저 접속 확인 | [x] |
| 바인드 마운트 변경 반영 확인 | [x] |
| Docker 볼륨 생성 및 영속성 검증 | [x] |
| Git 사용자 정보·기본 브랜치 설정 | [x] |
| GitHub 저장소 연동 | [x] |


## 4. 터미널 조작 로그

### 현재 위치 확인
```bash
$ pwd
/Users/jeongjaeyoon/Documents/GitHub/codyssey1
```

### 목록 확인 (숨김 파일 포함)
```bash
$ ls -la
total 32
drwxr-xr-x@  6 jeongjaeyoon  staff   192 Apr  1 22:30 .
drwxr-xr-x@ 21 jeongjaeyoon  staff   672 Apr  1 21:54 ..
drwxr-xr-x  10 jeongjaeyoon  staff   320 Apr  1 21:54 .git
-rw-r--r--   1 jeongjaeyoon  staff    10 Apr  1 21:54 .gitignore
drwxr-xr-x   2 jeongjaeyoon  staff    64 Apr  1 22:30 app
-rw-r--r--   1 jeongjaeyoon  staff   895 Apr  1 22:30 Dockerfile
```

### 디렉토리 생성 및 이동
```bash
$ mkdir -p practice/subdir
$ cd practice/subdir
$ pwd
/Users/jeongjaeyoon/Documents/GitHub/codyssey1/practice/subdir
$ cd ../..
```

### 파일 생성, 복사, 이동, 삭제
```bash
# 빈 파일 생성
$ touch practice/sample.txt

# 파일 내용 작성 및 확인
$ echo "Hello, Docker!" > practice/sample.txt
$ cat practice/sample.txt
Hello, Docker!

# 파일 복사
$ cp practice/sample.txt practice/sample_backup.txt

# 파일 이름 변경 (이동)
$ mv practice/sample_backup.txt practice/renamed.txt

# 목록 확인
$ ls -la practice/
total 16
drwxr-xr-x  4 jeongjaeyoon  staff  128 Apr  1 22:30 .
drwxr-xr-x  7 jeongjaeyoon  staff  224 Apr  1 22:30 ..
drwxr-xr-x  2 jeongjaeyoon  staff   64 Apr  1 22:30 subdir
-rw-r--r--  1 jeongjaeyoon  staff   15 Apr  1 22:30 renamed.txt
-rw-r--r--  1 jeongjaeyoon  staff   15 Apr  1 22:30 sample.txt

# 파일 삭제
$ rm practice/renamed.txt

# 디렉토리 삭제
$ rm -r practice/
```


## 5. 권한 실습

### 권한 표기 읽는 법

```
-rw-r--r--  1 user group  size  date  filename
 └┬┘└┬┘└┬┘
  │  │  └── others: r-- (읽기만 가능, 4)
  │  └───── group:  r-- (읽기만 가능, 4)
  └──────── owner:  rw- (읽기+쓰기, 6)
```

- `r` = read (읽기) = 4
- `w` = write (쓰기) = 2
- `x` = execute (실행) = 1
- `755` = owner:rwx(7), group:r-x(5), others:r-x(5)
- `644` = owner:rw-(6), group:r--(4), others:r--(4)

### 파일 권한 변경 실험

```bash
# 테스트용 파일 생성
$ touch permission_test.txt
$ ls -la permission_test.txt
-rw-r--r--  1 jeongjaeyoon  staff  0 Apr  1 22:30 permission_test.txt

# 권한 변경: 644 → 755
$ chmod 755 permission_test.txt
$ ls -la permission_test.txt
-rwxr-xr-x  1 jeongjaeyoon  staff  0 Apr  1 22:30 permission_test.txt

# 권한 변경: 755 → 600 (owner만 읽기+쓰기)
$ chmod 600 permission_test.txt
$ ls -la permission_test.txt
-rw-------  1 jeongjaeyoon  staff  0 Apr  1 22:30 permission_test.txt

# 정리
$ rm permission_test.txt
```

### 디렉토리 권한 변경 실험

```bash
# 테스트용 디렉토리 생성
$ mkdir permission_dir
$ ls -ld permission_dir
drwxr-xr-x  2 jeongjaeyoon  staff  64 Apr  1 22:30 permission_dir

# 권한 변경: 755 → 700 (owner만 접근 가능)
$ chmod 700 permission_dir
$ ls -ld permission_dir
drwx------  2 jeongjaeyoon  staff  64 Apr  1 22:30 permission_dir

# 원상복구 및 정리
$ chmod 755 permission_dir
$ rm -r permission_dir
```


## 6. Docker 설치 및 기본 점검

### docker --version
```bash
$ docker --version
Docker version 28.5.2, build ecc6942
```

### docker info (핵심 부분)
```bash
$ docker info
Client:
 Version:    28.5.2
 Context:    orbstack
 ...
Server:
 Containers: 0
  Running: 0
  Paused: 0
  Stopped: 0
 Images: 0
 Server Version: 28.5.2
 Storage Driver: overlay2
  Backing Filesystem: btrfs
 Operating System: OrbStack
 OSType: linux
 Architecture: aarch64
 CPUs: 8
 Total Memory: 7.808GiB
 ...
```

**확인 결과:** OrbStack을 통해 Docker 엔진이 정상 구동 중이다. Context가 `orbstack`으로 설정되어 있고 Server가 응답한다.

---

## 7. Docker 기본 운영 명령

### 이미지 다운로드 및 목록 확인
```bash
# nginx 이미지 pull 
$ docker pull nginx:alpine
alpine: Pulling from library/nginx
d8ad8cd72600: Already exists
5c54475b1707: Already exists
f3cd139bc09d: Already exists
25adace5af65: Already exists
8653d9094a72: Already exists
c31eed8447fd: Already exists
3dbfa89fa4bb: Already exists
2286bacaa097: Already exists
Digest: sha256:e7257f1ef28ba17cf7c248cb8ccf6f0c6e0228ab9c315c152f9c203cd34cf6d1
Status: Downloaded newer image for nginx:alpine
docker.io/library/nginx:alpine

# hello-world 이미지 pull
$ docker pull hello-world
Using default tag: latest
latest: Pulling from library/hello-world
58dee6a49ef1: Pull complete
Digest: sha256:452a468a4bf985040037cb6d5392410206e47db9bf5b7278d281f94d1c2d0931
Status: Downloaded newer image for hello-world:latest
docker.io/library/hello-world:latest

# 다운로드 한 image
$ docker images
REPOSITORY    TAG       IMAGE ID       CREATED        SIZE
nginx         alpine    e7b8033f1661   7 days ago       61.6MB
hello-world   latest    eb84fdc6f2a3   8 days ago       5.2kB
```

### 컨테이너 실행 및 목록 확인
```bash
# hello-world 컨테이너 실행
$ docker run --name hello-test hello-world
Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (arm64v8)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/


# 실행 중인 컨테이너
$ docker ps
CONTAINER ID   IMAGE          COMMAND                   CREATED          STATUS                    PORTS                                     NAMES

# 전체 컨테이너 (중지된 것 포함)
$ docker ps -a
CONTAINER ID   IMAGE          COMMAND                   CREATED              STATUS                          PORTS                                     NAMES
388e31eff3f4   hello-world    "/hello"                  About a minute ago   Exited (0) About a minute ago                                             hello-test

# nginx 컨테이너 실행
$ docker run -d --name nginx-running nginx:alpine
b5076ac1d50b8583ab6a0b12bcb3c29b155183e60d26394ce8338affd6f6de92

# nginx:alpine 실행 중 확인
$ docker ps
CONTAINER ID   IMAGE          COMMAND                   CREATED              STATUS                    PORTS                                     NAMES
b5076ac1d50b   nginx:alpine   "/docker-entrypoint.…"   About a minute ago   Up About a minute         80/tcp                                    nginx-running

# nginx:alpine 중지해보기
$ docker stop nginx-running
nginx-running

# 중지 된 것 확인
$ docker ps -a
CONTAINER ID   IMAGE          COMMAND                   CREATED             STATUS                       PORTS                                     NAMES
b5076ac1d50b   nginx:alpine   "/docker-entrypoint.…"   2 minutes ago       Exited (0) 13 seconds ago                                              nginx-running
388e31eff3f4   hello-world    "/hello"                  6 minutes ago       Exited (0) 6 minutes ago                                               hello-test

# 중지 된 거 다시 시작
$ docker start nginx-running
nginx-running

# 확인
$ docker ps -a
CONTAINER ID   IMAGE          COMMAND                   CREATED             STATUS                       PORTS                                     NAMES
b5076ac1d50b   nginx:alpine   "/docker-entrypoint.…"   3 minutes ago       Up 8 seconds                 80/tcp                                    nginx-running
388e31eff3f4   hello-world    "/hello"                  6 minutes ago       Exited (0) 6 minutes ago                                               hello-test
```

### 로그 확인
```bash
$ docker logs hello-test
Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
    (arm64v8)
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.

To try something more ambitious, you can run an Ubuntu container with:
 $ docker run -it ubuntu bash

Share images, automate workflows, and more with a free Docker ID:
 https://hub.docker.com/

For more examples and ideas, visit:
 https://docs.docker.com/get-started/
```

### 리소스 확인
```bash
# 실행 중인 컨테이너가 있을 때
$ docker stats --no-stream
CONTAINER ID   NAME            CPU %     MEM USAGE / LIMIT     MEM %     NET I/O           BLOCK I/O         PIDS
b5076ac1d50b   nginx-running   0.00%     7.68MiB / 7.808GiB    0.10%     830B / 126B       7.29MB / 4.1kB    9
```

## 8. 컨테이너 실행 실습

### hello-world 실행
```bash
$ docker run --name hello-test hello-world

Hello from Docker!
This message shows that your installation appears to be working correctly.

To generate this message, Docker took the following steps:
 1. The Docker client contacted the Docker daemon.
 2. The Docker daemon pulled the "hello-world" image from the Docker Hub.
 3. The Docker daemon created a new container from that image which runs the
    executable that produces the output you are currently reading.
 4. The Docker daemon streamed that output to the Docker client, which sent it
    to your terminal.
```

### ubuntu 컨테이너 실행 및 내부 진입
```bash
# ubuntu 이미지 다운로드 및 대화형 실행
$ docker run -it --name ubuntu-test ubuntu /bin/bash

root@6fa3060bc725:/# ls
bin  boot  dev  etc  home  lib  media  mnt  opt  proc  root  run  sbin  srv  sys  tmp  usr  var

root@6fa3060bc725:/# echo "Hello from inside Ubuntu container!"
Hello from inside Ubuntu container!

root@6fa3060bc725:/# cat /etc/os-release
PRETTY_NAME="Ubuntu 24.04.4 LTS"
NAME="Ubuntu"
VERSION_ID="24.04"
VERSION="24.04.4 LTS (Noble Numbat)"
VERSION_CODENAME=noble
ID=ubuntu
ID_LIKE=debian
HOME_URL="https://www.ubuntu.com/"
SUPPORT_URL="https://help.ubuntu.com/"
BUG_REPORT_URL="https://bugs.launchpad.net/ubuntu/"
PRIVACY_POLICY_URL="https://www.ubuntu.com/legal/terms-and-policies/privacy-policy"
UBUNTU_CODENAME=noble
LOGO=ubuntu-logo

root@6fa3060bc725:/# exit
exit
```

### attach vs exec 차이 정리

| 방식 | 명령 | 특징 |
|------|------|------|
| `attach` | `docker attach <container>` | 컨테이너의 메인 프로세스(PID 1)에 직접 붙음. exit 시 컨테이너가 종료됨 |
| `exec` | `docker exec -it <container> bash` | 컨테이너 안에서 새 프로세스를 실행. exit해도 컨테이너는 계속 실행됨 |

```bash
# attach 예제 보기 curl http://localhost
192.168.215.1 - - [01/Apr/2026:14:57:09 +0000] "GET / HTTP/1.1" 200 896 "-" "curl/8.5.0" "-"

# exec 방식 (권장): 컨테이너를 살려두면서 접속
$ docker run -d --name nginx-running nginx:alpine
$ docker exec -it nginx-running sh
/ # ls
/ # exit
$ docker ps   # 컨테이너가 여전히 Running 상태
```

## 9. 커스텀 이미지 제작 (Dockerfile)

### 선택 방식: (A) 웹 서버 베이스 이미지 + 정적 콘텐츠 교체

**베이스 이미지:** `nginx:alpine` (공식 nginx 경량 이미지)

### 커스텀 포인트 요약

| 포인트 | 내용 | 목적 |
|--------|------|------|
| LABEL | maintainer, description, version 추가 | 이미지 메타데이터 관리 |
| COPY (설정) | `nginx.conf` → `/etc/nginx/conf.d/default.conf` | `charset utf-8` 설정으로 한글 깨짐 방지 |
| COPY (콘텐츠) | `app/index.html` → `/usr/share/nginx/html/` | 기본 환영 페이지를 커스텀 페이지로 교체 |
| HEALTHCHECK | 30초마다 `wget`으로 응답 확인 | 컨테이너 상태 자동 모니터링 |

### Dockerfile

```dockerfile
FROM nginx:alpine

LABEL maintainer="whitecy01"
LABEL description="Dev Workstation - Custom Nginx Web Server"
LABEL version="1.0"

# nginx 설정 파일 교체 (charset utf-8 - 한글 깨짐 방지)
COPY nginx.conf /etc/nginx/conf.d/default.conf

# 정적 콘텐츠 교체
COPY app/index.html /usr/share/nginx/html/index.html

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://localhost/ || exit 1

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

### 빌드 명령 및 결과

```bash
$ docker build -t my-nginx:1.0 .
[+] Building 0.3s (8/8) FINISHED                                                                                               docker:orbstack
 => [internal] load build definition from Dockerfile                                                                                      0.0s
 => => transferring dockerfile: 1.06kB                                                                                                    0.0s
 => [internal] load metadata for docker.io/library/nginx:alpine                                                                           0.0s
 => [internal] load .dockerignore                                                                                                         0.0s
 => => transferring context: 2B                                                                                                           0.0s
 => CACHED [1/3] FROM docker.io/library/nginx:alpine                                                                                      0.0s
 => [internal] load build context                                                                                                         0.0s
 => => transferring context: 89B                                                                                                          0.0s
 => [2/3] COPY nginx.conf /etc/nginx/conf.d/default.conf                                                                                  0.1s
 => [3/3] COPY app/index.html /usr/share/nginx/html/index.html                                                                            0.1s
 => exporting to image                                                                                                                    0.0s
 => => exporting layers                                                                                                                   0.0s
 => => writing image sha256:1379b542b17955a5d8b3b5672777cc29c211724a6ce34b5dfe4bdbe6ef3ef4c5                                              0.0s
 => => naming to docker.io/library/my-nginx:1.0                                                                                           0.0s

View build details: docker-desktop://dashboard/build/orbstack/orbstack/k1nstu00bl32s5jkdy4ay9k2r

$ docker images
REPOSITORY   TAG       IMAGE ID       CREATED       SIZE
my-nginx     1.0       6caa9c1407eb   2 hours ago   61.6MB
```


## 10. 포트 매핑 및 접속 증거

### 포트 매핑이 필요한 이유

Docker 컨테이너는 격리된 네트워크 환경에서 실행된다. 컨테이너 내부 포트(80)는 호스트(내 맥)에서 바로 접근할 수 없다. `-p <host_port>:<container_port>` 옵션으로 호스트 포트와 컨테이너 포트를 연결해야 외부에서 접근 가능해진다.

### 실행 명령

```bash
$ docker run -d --name my-nginx -p 8080:80 my-nginx:1.0
0e0f3250cccbf99ab609ced1b37054e30e940e6bd4211877b2e57d5c1821de2a

$ docker ps
CONTAINER ID   IMAGE          COMMAND                   CREATED          STATUS                      PORTS                                     NAMES
0e0f3250cccb   my-nginx:1.0   "/docker-entrypoint.…"   15 minutes ago   Up 15 minutes (unhealthy)   0.0.0.0:8080->80/tcp, [::]:8080->80/tcp   my-nginx
```

### curl 응답 확인

```bash
$ curl http://localhost:8080
...
<body>
  <div class="container">
    <h1>Dev Workstation</h1>
    <p>Docker + OrbStack + Nginx 기반 커스텀 웹서버</p>
    <p>컨테이너가 정상적으로 실행되고 있습니다.</p>
    <div class="stack">
      <span class="badge">Docker 28.5.2</span>
      <span class="badge">OrbStack</span>
      <span class="badge">Nginx</span>
      <span class="badge">macOS</span>
    </div>
  </div>
</body>
</html>
```

### 브라우저 접속 화면
![브라우저 접속 화면](docs/screenshot-browser.png)


## 11. Docker 볼륨 영속성 검증

### 바인드 마운트 (Bind Mount)

호스트의 특정 디렉토리를 컨테이너 내부에 직접 연결한다. 호스트 파일 변경이 즉시 컨테이너에 반영된다.

```bash
# 바인드 마운트로 실행
$ docker run -d --name nginx-bind -p 8081:80 \
  -v $(pwd)/app:/usr/share/nginx/html \
  nginx:alpine

# 호스트에서 파일 수정
$ echo '<h1>Bind Mount Test - Changed!</h1>' > app/test.html

# 컨테이너에서 즉시 반영 확인
$ curl http://localhost:8081/test.html
<h1>Bind Mount Test - Changed!</h1>

# 정리
$ docker stop nginx-bind && docker rm nginx-bind
$ rm app/test.html
```

### Docker 볼륨 (영속성 검증)

Docker가 관리하는 볼륨은 컨테이너를 삭제해도 데이터가 유지된다.

```bash
# 1. 볼륨 생성
$ docker volume create my-data
my-data

$ docker volume ls
DRIVER    VOLUME NAME
local     my-data

# 2. 볼륨을 연결한 컨테이너 실행 및 데이터 저장
$ docker run -d --name data-writer \
  -v my-data:/data \
  ubuntu \
  bash -c "echo 'Docker 볼륨 영속성 테스트' > /data/persistent.txt && sleep 3600"

# 3. 데이터 확인
$ docker exec data-writer cat /data/persistent.txt
Docker 볼륨 영속성 테스트

# 4. 컨테이너 삭제
$ docker stop data-writer && docker rm data-writer
data-writer

# (출력 없음 - 컨테이너가 완전히 삭제됨)
$ docker ps -a | grep data-writer


# 5. 새 컨테이너로 데이터 유지 확인
$ docker run --rm -v my-data:/data ubuntu cat /data/persistent.txt
Docker 볼륨 영속성 테스트
# ↑ 컨테이너를 삭제했지만 데이터가 그대로 남아있음

# 6. 볼륨 상세 정보
$ docker volume inspect my-data
[
    {
        "CreatedAt": "2026-04-01T22:29:54+09:00",
        "Driver": "local",
        "Labels": null,
        "Mountpoint": "/var/lib/docker/volumes/my-data/_data",
        "Name": "my-data",
        "Options": null,
        "Scope": "local"
    }
]
```

**검증 결과:** 컨테이너를 삭제(`docker rm`)한 후에도 볼륨에 저장된 데이터가 유지되었다. 볼륨은 컨테이너 생명주기와 독립적으로 관리된다.

## 12. Git 설정 및 GitHub 연동

### Git 사용자 정보 확인

```bash
$ git config --list
credential.helper=osxkeychain
init.defaultbranch=main
filter.lfs.clean=git-lfs clean -- %f
filter.lfs.smudge=git-lfs smudge -- %f
filter.lfs.process=git-lfs filter-process
filter.lfs.required=true
user.name=whitecy01
user.email=whitecy01@naver.com
core.autocrlf=input
```

**확인 사항:**
- `user.name`: whitecy01
- `user.email`: whitecy01@naver.com
- `init.defaultbranch`: main (기본 브랜치 설정 완료)

### GitHub 저장소 연동

```bash
$ git remote -v
origin  https://github.com/whitecy01/codyssey1.git (fetch)
origin  https://github.com/whitecy01/codyssey1.git (push)

$ git log --oneline
c181085 (HEAD -> main, origin/main) feat : 1주차 과제
```
![github 화면](docs/github.png)

### Git과 GitHub 역할 차이

| 항목 | Git | GitHub |
|------|-----|--------|
| 정의 | 로컬 버전 관리 시스템 | Git 저장소 원격 호스팅 플랫폼 |
| 위치 | 내 컴퓨터 (로컬) | 인터넷 서버 (원격) |
| 주요 역할 | 변경 이력 추적, 브랜치 관리 | 협업, PR, 코드 리뷰, 이슈 관리 |
| 오프라인 | 가능 | 불가 |

## 13. 트러블슈팅

### 트러블슈팅 1: OrbStack 미실행으로 docker 명령어 연결 실패

**문제:** OrbStack이 설치되어 있었지만 앱을 실행하지 않은 상태에서 `docker` 명령어를 실행하자 연결 오류가 발생했다.
```
Cannot connect to the Docker daemon at unix:///var/run/docker.sock. Is the docker daemon running?
```

**원인 가설:** OrbStack은 Docker Desktop과 달리 앱을 실행해야 내부 Docker 데몬이 구동된다. 앱이 꺼진 상태에서는 데몬이 없어 CLI 명령이 연결되지 않는다.

**확인:** `docker info` 실행 시 동일한 오류 발생. macOS 메뉴바에서 OrbStack이 실행 중이 아님을 확인.

**해결:** OrbStack 앱을 실행하자 Docker 데몬이 구동되었고, `docker info`에서 `Context: orbstack`, `Server Version: 28.5.2`가 정상 출력되었다.

### 트러블슈팅 2: docker build 시 COPY 경로 오류

**문제:** Dockerfile에서 `COPY index.html ...`로 작성했더니 빌드 오류가 발생했다.
```
ERROR [2/2] COPY index.html /usr/share/nginx/html/index.html
failed to solve: failed to read dockerfile: ...
COPY failed: file not found in build context or excluded by .dockerignore: stat index.html
```

**원인 가설:** `docker build` 명령은 지정한 경로(`.`)를 빌드 컨텍스트로 사용한다. `index.html`이 `app/` 하위에 있는데 경로를 `index.html`로만 지정했기 때문이다.

**확인:** 빌드 컨텍스트(`.`)기준으로 파일 경로를 확인하니 `app/index.html`이 맞는 경로였다.

**해결:** Dockerfile의 COPY 경로를 `COPY app/index.html ...`로 수정하자 빌드가 성공했다.

*이 문서는 개발 워크스테이션 구축 미션의 모든 수행 내용을 포함한다.*

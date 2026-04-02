# 베이스 이미지: 공식 nginx (Alpine 기반 - 경량)
FROM nginx:alpine

# 커스텀 포인트 1: 메타데이터 레이블 추가
# 목적: 이미지 관리 및 추적을 위한 정보 기록
LABEL maintainer="whitecy01"
LABEL description="Dev Workstation - Custom Nginx Web Server"
LABEL version="1.0"

# 커스텀 포인트 2: nginx 설정 파일 교체
# 목적: charset utf-8 설정으로 한글 깨짐 방지
COPY nginx.conf /etc/nginx/conf.d/default.conf

# 커스텀 포인트 3: 정적 콘텐츠 교체
# 목적: 기본 nginx 환영 페이지 대신 커스텀 HTML 제공
COPY app/index.html /usr/share/nginx/html/index.html

# 커스텀 포인트 4: 헬스체크 추가
# 목적: 컨테이너가 정상적으로 응답하는지 주기적으로 확인
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://localhost/ || exit 1

# nginx 기본 포트 노출
EXPOSE 80

# nginx를 포그라운드로 실행 (컨테이너 유지)
CMD ["nginx", "-g", "daemon off;"]

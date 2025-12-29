FROM python:3.14-alpine

WORKDIR /app

RUN addgroup -g 10001 appgroup && adduser -D -u 10001 -G appgroup appuser && chown -R 10001:10001 /app

COPY app/hello.html /app/hello.html

USER 10001

EXPOSE 8000

CMD ["python", "-m", "http.server", "8000"]
# Агнаев Александр Юрьевич, лабораторная Kubernetes
## Описание
Это минимальный статический веб-сервис, раздающий файл hello.html с hello worldом, состоит из непосредственного одного файла в папке app.
## Docker
Docker-file назначает рабочий каталог /app, копирует в него hello.html. Далее создат пользователя и группу согласно требованиям, и затем выдает каталогу владельца. Затем фиксирует запуск контейнера от имени созданного пользователя, объявляет порт и запускает HTTP-сервер.
```
FROM python:3.14-alpine

WORKDIR /app

RUN addgroup -g 10001 appgroup && adduser -D -u 10001 -G appgroup appuser && chown -R 10001:10001 /app

COPY app/hello.html /app/hello.html

USER 10001

EXPOSE 8000

CMD ["python", "-m", "http.server", "8000"]
```
## Deployment
Манифест задает объект с именем web, а так же устанавливает количество реплик = 2, что поддерживает 2 запущенных пода и пересоздает их при сбоях. В шаблоне пода мы определяем контейнер из докер-образа, который мы опубликовали на докерхабе, и выставляем порт докер-образа. Также задаем контекст, который фиксирует запуск от нужного пользователя, и добавляем проверки livelnessProbe и readinessProbe, которые выполняют запросы на путь /hello.html на 8000ном порту. Проверки необходимы для автоматического перезапуска контейнера при ошибках, и для определения готовности приема трафика.
```
apiVersion: apps/v1
kind: Deployment
metadata:
  name: web
  labels:
    app: web
spec:
  replicas: 2
  selector:
    matchLabels:
      app: web
  template:
    metadata:
      labels:
        app: web
    spec:
      containers:
        - name: web
          image: alist4n/lab3:1.0.0
          ports:
            - containerPort: 8000
          securityContext:
            runAsUser: 10001
            runAsGroup: 10001
            allowPrivilegeEscalation: false
          livenessProbe:
            httpGet:
              path: /hello.html
              port: 8000
            initialDelaySeconds: 5
            periodSeconds: 10
            timeoutSeconds: 2
            failureThreshold: 3
          readinessProbe:
            httpGet:
              path: /hello.html
              port: 8000
            initialDelaySeconds: 2
            periodSeconds: 5
            timeoutSeconds: 2
            failureThreshold: 3
```
## Шаги выполнения
Сначала проведем сборку и запуск докер-контейнера локально:
![docker_build.png](screenshots/docker_build.png)![docker_run.png](screenshots/docker_run.png)
Проверим ответ курлом:
![local_answer.png](screenshots/local_answer.png)
Опубликуем образ на докерхабе(до этого был пуш без тэгов)
![docker_push_tagname.png](screenshots/docker_push_tagname.png)
Запустим локальный кластер с помощью kind:
![create_cluster.png](screenshots/create_cluster.png)
Установим образ с докерхаба в кластер и проверим его состояние:
![kubernetes_install_manifest.png](screenshots/kubernetes_install_manifest.png)
Выполним kubectl decribe deployment web:
![kubernetes_describe.png](screenshots/kubernetes_describe.png)
Дадим доступ к приложению извне кластера при помощи проброса порта:
![port_forward.png](screenshots/port_forward.png)
Проверим доступ к приложению обратившись на порт 8080:
![answer_from_new_port.png](screenshots/answer_from_new_port.png)
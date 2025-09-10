cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: greetings-deployment
spec:
  replicas: 3
  selector:
    matchLabels:
      app: helloworld-go
  template:
    metadata:
      labels:
        app: helloworld-go
    spec:
      containers:
        - name: helloworld-go
          # image: hari5115/greetings-app:0.0.1
          image: europe-west2-docker.pkg.dev/cashout-dev-a603/object-store/hari5115/greetings-app:0.0.1
          ports:
            - containerPort: 8080
          livenessProbe:
            httpGet:
              path: /greetings/health
              port: 8080
            initialDelaySeconds: 30
            periodSeconds: 10
            failureThreshold: 10
          readinessProbe:
            httpGet:
              path: /greetings/health
              port: 8080
            initialDelaySeconds: 30
            failureThreshold: 10
EOF


cat << EOF | kubectl apply -f -
apiVersion: v1
kind: Service
metadata:
  name: helloworld-go-service
spec:
  type: LoadBalancer
  ports:
    - port: 8080
      name: helloworld-go
  selector:
    app: helloworld-go
EOF
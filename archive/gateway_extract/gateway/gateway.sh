cat << EOF | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1beta1
kind: Gateway
metadata:
  name: external-gateway
  namespace: gateway-ns
spec:
  gatewayClassName: gke-l7-global-external-managed
  listeners:
  - name: http
    protocol: HTTP
    port: 80
    allowedRoutes:
      kinds:
      - kind: HTTPRoute
EOF


cat << EOF | kubectl apply -f -
### deploy.yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: app-deployment-1
  namespace: app-ns
spec:
  replicas: 1
  selector:
    matchLabels:
      app: app-1
  template:
    metadata:
      labels:
        app: app-1
    spec:
      containers:
        - name: nginx
          image: nginx:latest
          ports:
            - containerPort: 80
          args:
            - /bin/sh
            - -c
            - echo "This is app1 deployed in app-ns" > /usr/share/nginx/html/index.html && exec nginx -g 'daemon off;'

---
### service.yaml
apiVersion: v1
kind: Service
metadata:
  name: app-svc-1
  namespace: app-ns
spec:
  selector:
    app: app-1
  ports:
    - name: http
      port: 80
      targetPort: 80
  type: ClusterIP

EOF


cat << EOF | kubectl apply -f -
kind: HTTPRoute
apiVersion: gateway.networking.k8s.io/v1beta1
metadata:
  name: app-route
  namespace: app-ns
spec:
  parentRefs:
  - kind: Gateway
    name: external-gateway
    namespace: gateway-ns
  hostnames:
  - "demo-app.searceinc.net"
  rules:
  - backendRefs:
    - name: app-svc-1
      port: 80
EOF


cat << EOF | kubectl apply -f -
kind: HTTPRoute
apiVersion: gateway.networking.k8s.io/v1beta1
metadata:
  name: app-route
  namespace: app-ns
spec:
  parentRefs:
    - kind: Gateway
      name: external-gateway
      namespace: gateway-ns
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /greetings
      backendRefs:
        - name: app-svc-1
          port: 8080
EOF


kind: Gateway
apiVersion: gateway.networking.k8s.io/v1
metadata:
  name: asm-gateway
  namespace: asm-gateway
spec:
  gatewayClassName: asm-l7-gxlb
  listeners:
  - name: default
    protocol: HTTP
    port: 80
    allowedRoutes:
      namespaces:
        from: All
  - name: grpc-web
    protocol: HTTP
    port: {{ .Values.grpcWeb.port }}
    allowedRoutes:
      namespaces:
        from: All
  - name: grpc
    protocol: HTTP
    port: {{ .Values.grpc.port }}
    allowedRoutes:
      namespaces:
        from: All


cat << EOF | kubectl apply -f -
apiVersion: gateway.networking.k8s.io/v1
kind: Gateway
metadata:
  name: gateway
  namespace: ingress
  annotations:
    gateway.istio.io/controller-version: "5"
    internal.istio.io/export-service: "false"
    networking.istio.io/service-type: ClusterIP
spec:
  gatewayClassName: asm-l7-gxlb
  listeners:
  - name: grpc-web
    protocol: HTTP
    port: 50052
    allowedRoutes:
      namespaces:
        from: All
  - name: default
    port: 80
    protocol: HTTP
    allowedRoutes:
      namespaces:
        from: All
  - name: grpc
    protocol: HTTP
    port: 50051
    allowedRoutes:
      namespaces:
        from: All
EOF
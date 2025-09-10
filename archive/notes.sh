cat << EOF | kubectl apply -f -
kind: Gateway
apiVersion: gateway.networking.k8s.io/v1beta1
metadata:
  name: external-http
spec:
  gatewayClassName: gke-l7-global-external-managed
  listeners:
    - name: http
      protocol: HTTP
      port: 80
EOF

cat << EOF | kubectl apply -f -
kind: HTTPRoute
apiVersion: gateway.networking.k8s.io/v1beta1
metadata:
  name: helloworld-go-external
spec:
  parentRefs:
    - kind: Gateway
      name: external-http
  rules:
    - matches:
        - path:
            type: PathPrefix
            value: /greetings
      backendRefs:
        - name: helloworld-go-service
          port: 8080
EOF

cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: greetings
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

cat << EOF | kubectl apply -f -
apiVersion: networking.gke.io/v1
kind: HealthCheckPolicy
metadata:
  name: helloworld-go-healthcheck
spec:
  default:
    config:
      type: HTTP
      httpHealthCheck:
        port: 8080
        requestPath: /greetings/health
  targetRef:
    group: ""
    kind: Service
    name: helloworld-go-service
EOF



kubectl annotate serviceaccount creator iam.gke.io/gcp-service-account=workloads-sa@cashout-dev-a603.iam.gserviceaccount.com



apiVersion: v1
kind: ServiceAccount
metadata:
  name: greetings-service-account
  namespace: default  
  annotations:
    iam.gke.io/gcp-service-account: "workloads-sa@cashout-dev-a603.iam.gserviceaccount.com"


helm template creator /home/runner/work/golang-object-store/golang-object-store/infrastructure/creator 
-f /home/runner/work/golang-object-store/golang-object-store/infrastructure/creator/values-gar.yaml 
--set image.repository=europe-west2-docker.pkg.dev/cashout-dev-a603/helm-object-store/creator > 
/home/runner/work/golang-object-store/golang-object-store/deploy/app.yaml


helm template ${{ inputs.chart }} ${{ github.workspace }}/infrastructure/${{ inputs.chart }} 
-f ${{ github.workspace }}/infrastructure/${{ inputs.chart }}/${{ inputs.values }} 
--set image.repository=${{ inputs.region }}-docker.pkg.dev/${{ inputs.project_id }}/${{ inputs.artifact_registry }}/${{ inputs.image_repository }} > 
${{ github.workspace }}/deploy/app.yaml



# Source: creator/templates/manifest.yaml
apiVersion: v1
kind: ServiceAccount
metadata:
  name: creator
  namespace: golang-object-store
  labels:
    helm.sh/chart: creator-0.1.0
    app.kubernetes.io/name: creator
    app.kubernetes.io/instance: creator
    app.kubernetes.io/version: "0.1.0"
    app.kubernetes.io/managed-by: Helm
automountServiceAccountToken: true
---
# Source: creator/templates/manifest.yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: creator-rolebinding
  namespace: golang-object-store
subjects:
- kind: ServiceAccount
  name: creator
  namespace: golang-object-store
roleRef:
  apiGroup: rbac.authorization.k8s.io
      serviceAccountName: creator
      securityContext:
        {}
      containers:
        - name: creator
          securityContext:
            {}
          image: "europe-west2-docker.pkg.dev/cashout-dev-a603/object-store/creator:latest"
          imagePullPolicy: IfNotPresent
          ports:
            - name: default
              containerPort: 8080
              protocol: TCP
          env:
            - name: KUBECONFIG
              value: redis-config
            - name: namespace
              value: golang-object-store
          livenessProbe:
            httpGet:
              path: /liveness
              port: 8080
          readinessProbe:
            httpGet:
              path: /readiness
              port: 8080
          resources:
            {}
---
# Source: creator/templates/manifest.yaml
apiVersion: gateway.networking.k8s.io/v1
kind: HTTPRoute
metadata:
  name: creator
  namespace: golang-object-store
spec:
  hostnames: [local.golang-object-store.com]
  parentRefs:
  - name: gateway
    namespace: ingress
    sectionName: default
  rules:
  - matches:
    - path:
        type: PathPrefix
        value: /create
    backendRefs:
    - name: creator
      port: 80







cat << EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: test-pod
  namespace: default
spec:
  serviceAccountName: testsa
  containers:
  - name: test-pod
    image: google/cloud-sdk:slim
    command: ["sleep","infinity"]
    resources:
      requests:
        cpu: 500m
        memory: 512Mi
        ephemeral-storage: 10Mi
EOF


kubectl annotate serviceaccount creator \
    --namespace golang-object-store \
    iam.gke.io/gcp-service-account=workloads-sa@cashout-dev-a603.iam.gserviceaccount.com

gcloud iam service-accounts add-iam-policy-binding workloads-sa@cashout-dev-a603.iam.gserviceaccount.com \
    --role roles/iam.workloadIdentityUser \
    --member "serviceAccount:cashout-dev-a603.svc.id.goog[golang-object-store/creator]"

gcloud storage buckets add-iam-policy-binding gs://test-cashout \
    --role=roles/storage.objectViewer \
    --member=principal://iam.googleapis.com/projects/601883038104/locations/global/workloadIdentityPools/cashout-dev-a603.svc.id.goog/subject/ns/default/sa/testsa \
    --condition=None



cat << EOF | kubectl apply -f -
apiVersion: v1
kind: ServiceAccount
metadata:
  name: creator
  namespace: golang-object-store
  labels:
    helm.sh/chart: creator-0.1.0
    app.kubernetes.io/name: creator
    app.kubernetes.io/instance: creator
    app.kubernetes.io/version: "0.1.0"
    app.kubernetes.io/managed-by: Helm
automountServiceAccountToken: true
EOF

cat << EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: creator-rolebinding
  namespace: golang-object-store
subjects:
- kind: ServiceAccount
  name: creator
  namespace: golang-object-store
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: configmap-reader
EOF

cat << EOF | kubectl apply -f -
apiVersion: v1
kind: Service
metadata:
  name: creator
  namespace: golang-object-store
  labels:
    helm.sh/chart: creator-0.1.0
    app.kubernetes.io/name: creator
    app.kubernetes.io/instance: creator
    app.kubernetes.io/version: "0.1.0"
    app.kubernetes.io/managed-by: Helm
spec:
  type: ClusterIP
  ports:
    - port: 80
      targetPort: 8080
      protocol: 
      name:  default
  selector:
    app.kubernetes.io/name: creator
    app.kubernetes.io/instance: creator
EOF


cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: creator
  namespace: golang-object-store
  labels:
    helm.sh/chart: creator-0.1.0
    app.kubernetes.io/name: creator
    app.kubernetes.io/instance: creator
    app.kubernetes.io/version: "0.1.0"
    app.kubernetes.io/managed-by: Helm
spec:
  replicas: 1
  selector:
    matchLabels:
      app.kubernetes.io/name: creator
      app.kubernetes.io/instance: creator
  template:
    metadata:
      labels:
        app.kubernetes.io/name: creator
        app.kubernetes.io/instance: creator
    spec:
      serviceAccountName: creator
      securityContext:
        {}
      containers:
        - name: creator
          securityContext:
            {}
          image: "europe-west2-docker.pkg.dev/cashout-dev-a603/object-store/creator:latest"
          imagePullPolicy: IfNotPresent
          ports:
            - name: default
              containerPort: 8080
              protocol: TCP
          env:
            - name: KUBECONFIG
              value: redis-config
            - name: namespace
              value: golang-object-store
          livenessProbe:
            httpGet:
              path: /liveness
              port: 8080
          readinessProbe:
            httpGet:
              path: /readiness
              port: 8080
          resources:
            {}
EOF


cat <<EOF >> values-common.yaml
ingress:
  namespace: ingress
namespace: golang-object-store
pubsub:
  host: host.docker.internal
  port: 8085
  projectid: cashout-dev-a603
  subscription: creator-subscription
  emulator: false
redis:
- host: 10.240.0.4
  port: 6379
grpc:
  enabled: true
  port: 50051
EOF






cat <<EOF >> values-creator.yaml

replicaCount: 1
namespace: golang-object-store
image:
  repository: europe-west2-docker.pkg.dev/cashout-dev-a603/object-store/creator
  pullPolicy: IfNotPresent
  tag: "latest"


imagePullSecrets: []
nameOverride: ""
fullnameOverride: ""

serviceAccount:
  create: true
  automount: true
  # Annotations to add to the service account
  annotations: {}
  # The name of the service account to use.
  # If not set and create is true, a name is generated using the fullname template
  name: ""

podAnnotations: {}
podLabels: {
  testing_label_key: creator
}

podSecurityContext: {}
  # fsGroup: 2000

rolebindings:
- name: configmap-reader
  serviceAccountName: creator
  namespace: golang-object-store

securityContext: {}
  # capabilities:
  #   drop:
  #   - ALL
  # readOnlyRootFilesystem: true
  # runAsNonRoot: true
  # runAsUser: 1000

service:
  type: ClusterIP
  ports:
  - name: default
    port: 80
    targetPort: 8080

ingress:
  enabled: true
  grpc: false
  className: ""
  annotations: {}
    # kubernetes.io/ingress.class: nginx
    # kubernetes.io/tls-acme: "true"
  hosts:
    - host: local.golang-object-store.com
      paths:
        - path: /create
          pathType: PathPrefix
  tls: []
  #  - secretName: chart-example-tls
  #    hosts:
  #      - chart-example.local

resources: {}

autoscaling:
  enabled: false
  minReplicas: 1
  maxReplicas: 100
  targetCPUUtilizationPercentage: 80
  targetMemoryUtilizationPercentage: 80


volumes: []
volumeMounts: []
nodeSelector: {}
tolerations: []
affinity: {}
env:
    configValue: "gar"
EOF



cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: greetings
  namespace: golang-object-store
spec:
  replicas: 1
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
kind: ConfigMap
metadata:
  name: test-config
  namespace: golang-object-store
data:
  example.key: "hariprasad"
  another.key: "sundaresan"
EOF

cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: config-reader
  namespace: golang-object-store
spec:
  replicas: 1
  selector:
    matchLabels:
      app: config-reader
  template:
    metadata:
      labels:
        app: config-reader
    spec:
      containers:
      - name: config-reader
        image: busybox
        command: ["/bin/sh", "-c", "while true; do cat /etc/config/example.key /etc/config/another.key; sleep 30; done"]
        volumeMounts:
        - name: config-volume
          mountPath: /etc/config
      volumes:
      - name: config-volume
        configMap:
          name: test-config
EOF


kubectl logs pod/config-reader-6566f6b995-x8r78 -n golang-object-store

cat << EOF | kubectl apply -f -
apiVersion: v1
kind: Pod
metadata:
  name: busybox-debug
  namespace: rtest
spec:
  serviceAccountName: custom-service-account
  containers:
  - name: busybox
    image: busybox:1.35
    command: ["sleep", "3600"]
    stdin: true
    tty: true
  restartPolicy: Never
EOF

cat << EOF | kubectl apply -f -
apiVersion: v1
kind: ServiceAccount
metadata:
  name: custom-service-account
  namespace: rtest

---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: default
  name: namespace-reader
rules:
- apiGroups: [""]
  resources: ["namespaces"]
  verbs: ["get", "list"]


---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: namespace-reader-binding
  namespace: default
subjects:
- kind: ServiceAccount
  name: custom-service-account
  namespace: default
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: namespace-reader

EOF

cat << EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: namespace-reader
rules:
- apiGroups: [""]
  resources: ["namespaces"]
  verbs: ["get", "list"]

---
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRoleBinding
metadata:
  name: namespace-reader-binding
subjects:
- kind: ServiceAccount
  name: custom-service-account
  namespace: default
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: ClusterRole
  name: namespace-reader

EOF


cat << EOF | kubectl apply -f -

apiVersion: v1
kind: ServiceAccount
metadata:
  name: rtest
  namespace: rtest

---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: configmap-reader
  namespace: rtest 
rules:
- apiGroups: [""]
  resources: ["configmaps"]
  verbs: ["get", "list"]

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: configmap-reader-binding
  namespace: rtest
subjects:
- kind: ServiceAccount
  name: rtest 
  namespace: rtest
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: configmap-reader

---
apiVersion: v1
kind: Pod
metadata:
  name: rtest
  namespace: rtest
spec:
  serviceAccountName: rtest
  containers:
  - name: busybox
    image: busybox:1.35
    command: ["sleep", "3600"]
    stdin: true
    tty: true
  restartPolicy: Never
EOF

cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: rtest-deployment
  namespace: rtest
spec:
  replicas: 1
  selector:
    matchLabels:
      app: rtest
  template:
    metadata:
      labels:
        app: rtest
    spec:
      serviceAccountName: rtest
      containers:
      - name: busybox
        image: busybox:1.35
        command: ["sleep", "3600"]
        stdin: true
        tty: true
      restartPolicy: Always
EOF

cat << EOF | kubectl apply -f -
apiVersion: v1
kind: ConfigMap
metadata:
  name: rtest-cm
  namespace: rtest
data:
  rtest-config: |
    {
      "name": "rtest",
      "id": "1"
    }
EOF

cat << EOF | kubectl apply -f -
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  namespace: golang-object-store
  name: configmap-reader
rules:
- apiGroups: [""]
  resources: ["configmaps"]
  verbs: ["get", "list", "watch"]
EOF

cat << EOF | kubectl apply -f -
apiVersion: v1
kind: ConfigMap
metadata:
  name: pubsub-config
  namespace: golang-object-store
data:
  pubsub: |
    host: 
    port: 
    projectid: cashout-dev-a603
    subscription: creator-subscription
    emulator: false
EOF

cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: network-tester
  namespace: golang-object-store
spec:
  replicas: 1
  selector:
    matchLabels:
      app: network-tester
  template:
    metadata:
      labels:
        app: network-tester
    spec:
      serviceAccountName: creator
      containers:
      - name: network-tester
        image: alpine:latest
        command: ["/bin/sh"]
        args: ["-c", "while true; do ping google.com; curl example.com; kubectl get pods; telnet example.com 80; sleep 10; done"]
EOF



--set registry=${{ inputs.region }}-docker.pkg.dev/${{ inputs.project_id }}/${{ inputs.registry }} \
--set image.repository=${{ inputs.region }}-docker.pkg.dev/${{ inputs.project_id }} > ${{ github.workspace }}/deploy/app.yaml
        


--set europe-west2-docker.pkg.dev/cashout-dev-a603/helm-creator \
--set image.repository=europe-west2-docker.pkg.dev/cashout-dev-a603 > ${{ github.workspace }}/deploy/app.yaml

registry =  europe-west2-docker.pkg.dev/cashout-dev-a603/helm-creator
image.repository = europe-west2-docker.pkg.dev/cashout-dev-a603


namespace: golang-object-store

image:
  repository: europe-west2-docker.pkg.dev/cashout-dev-a603/object-store/creator
  pullPolicy: IfNotPresent
  # Overrides the image tag whose default is the chart appVersion.
  tag: "latest"


europe-west2-docker.pkg.dev/cashout-dev-a603/helm-creator/creator


helm template ${{ env.chart_name }} ${{ github.workspace }}/helm/${{ inputs.chart }} \
          -f ${{ github.workspace }}/helm/${{ inputs.chart }}/${{ inputs.values }} \
          --set registry=${{ inputs.region }}-docker.pkg.dev/${{ inputs.project_id }}/${{ inputs.registry }} \
          --set image.repository=${{ inputs.region }}-docker.pkg.dev/${{ inputs.project_id }} > ${{ github.workspace }}/deploy/app.yaml
      

deployment 
europe-west2-docker.pkg.dev/cashout-dev-a603:latest



kubectl annotate serviceaccount creator \
iam.gke.io/gcp-service-account=workloads-sa@cashout-dev-a603.iam.gserviceaccount.com \
-n golang-object-store

cat << EOF | kubectl apply -f -
apiVersion: networking.istio.io/v1alpha3
kind: ServiceEntry
metadata:
  name: google-pubsub
  namespace: golang-object-store
spec:
  hosts:
  - "*.googleapis.com"
  ports:
  - number: 443
    name: https
    protocol: TLS
  resolution: DNS
  location: MESH_EXTERNAL
EOF


pubsub.googleapis.com:443
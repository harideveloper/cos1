cat << EOF | kubectl apply -f -
apiVersion: v1
kind: ServiceAccount
metadata:
  name: test2
  namespace: golang-object-store

---
apiVersion: rbac.authorization.k8s.io/v1
kind: Role
metadata:
  name: test2-configmap-reader
  namespace: golang-object-store 
rules:
- apiGroups: [""]
  resources: ["configmaps"]
  verbs: ["get", "list"]

---
apiVersion: rbac.authorization.k8s.io/v1
kind: RoleBinding
metadata:
  name: test2-configmap-reader-binding
  namespace: golang-object-store
subjects:
- kind: ServiceAccount
  name: test2 
  namespace: test2
roleRef:
  apiGroup: rbac.authorization.k8s.io
  kind: Role
  name: test2-configmap-reader

---
apiVersion: apps/v1
kind: Deployment
metadata:
  name: test2
  namespace: golang-object-store
spec:
  replicas: 1
  selector:
    matchLabels:
      app: test2
  template:
    metadata:
      labels:
        app: test2
    spec:
      serviceAccountName: test2
      containers:
      - name: busybox
        image: busybox:1.35
        command: ["sleep", "3600"]
        stdin: true
        tty: true
      restartPolicy: Always

---
apiVersion: v1
kind: ConfigMap
metadata:
  name: test2-cm
  namespace: golang-object-store
data:
  rtest-config: |
    {
      "name": "rtest",
      "id": "1"
    }
EOF


cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: rtest-kubectl
  namespace: rtest
spec:
  replicas: 1
  selector:
    matchLabels:
      app: kubectl
  template:
    metadata:
      labels:
        app: kubectl
    spec:
      serviceAccountName: rtest
      containers:
      - name: kubectl-container
        image: bitnami/kubectl:latest
        command:
        - sleep
        - "3600"  # Keeps the pod running
        # Add args if needed
EOF


cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: debug-kubectl
  namespace: golang-object-store
spec:
  replicas: 1
  selector:
    matchLabels:
      app: kubectl
  template:
    metadata:
      labels:
        app: kubectl
    spec:
      serviceAccountName: creator
      containers:
      - name: kubectl-container
        image: bitnami/kubectl:latest
        command:
        - sleep
        - "3600"  # Keeps the pod running
        # Add args if needed
EOF

cat << EOF | kubectl apply -f -
apiVersion: apps/v1
kind: Deployment
metadata:
  name: busybox
  namespace: golang-object-store
spec:
  replicas: 1
  selector:
    matchLabels:
      app: busybox
  template:
    metadata:
      labels:
        app: busybox
    spec:
      serviceAccountName: creator
      containers:
      - name: busybox
        image: busybox:1.35
        command: ["sleep", "3600"]
        stdin: true
        tty: true
EOF
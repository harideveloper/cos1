gcloud auth configure-docker europe-west2-docker.pkg.dev
gcloud auth application-default print-access-token | helm registry login -u oauth2accesstoken --password-stdin https://europe-west2-docker.pkg.dev
helm install creator oci://europe-west2-docker.pkg.dev/cashout-dev-a603/helm-object-store/creator --set image.repository="europe-west2-docker.pkg.dev/cashout-dev-a603/object-store/creator" --set image.tag="latest"
helm install common oci://europe-west2-docker.pkg.dev/cashout-dev-a603/helm-object-store/common --set image.repository="europe-west2-docker.pkg.dev/cashout-dev-a603/object-store/common" --set image.tag="latest"
helm install destroyer oci://europe-west2-docker.pkg.dev/cashout-dev-a603/helm-object-store/destroyer -f values-gar.yaml 


helm install common oci://europe-west2-docker.pkg.dev/cashout-dev-a603/helm-object-store/common -f golang-object-store/infrastructure/common/values-gar.yaml
helm install creator oci://europe-west2-docker.pkg.dev/cashout-dev-a603/helm-object-store/creator -f golang-object-store/infrastructure/creator/values-gar.yaml
helm install destroyer oci://europe-west2-docker.pkg.dev/cashout-dev-a603/helm-object-store/destroyer -f golang-object-store/infrastructure/destroyer/values-gar.yaml


time=2024-08-23T09:26:46.476Z level=ERROR source=/go/src/utils/kubernetesutil/kubernetes.go:52 msg="failed to get config map attempt 0: Get \"https://10.30.0.1:443/api/v1/namespaces/golang-object-store/configmaps/pubsub-config\": dial tcp 10.30.0.1:443: connect: connection refused"
time=2024-08-23T09:26:47.478Z level=ERROR source=/go/src/utils/kubernetesutil/kubernetes.go:52 msg="failed to get config map attempt 1: Get \"https://10.30.0.1:443/api/v1/namespaces/golang-object-store/configmaps/pubsub-config\": dial tcp 10.30.0.1:443: connect: connection refused"
time=2024-08-23T09:26:48.479Z level=ERROR source=/go/src/utils/kubernetesutil/kubernetes.go:52 msg="failed to get config map attempt 2: Get \"https://10.30.0.1:443/api/v1/namespaces/golang-object-store/configmaps/pubsub-config\": dial tcp 10.30.0.1:443: connect: connection refused"
time=2024-08-23T09:26:49.479Z level=ERROR source=/go/src/utils/kubernetesutil/kubernetes.go:52 msg="failed to get config map attempt 3: Get \"https://10.30.0.1:443/api/v1/namespaces/golang-object-store/configmaps/pubsub-config\": dial tcp 10.30.0.1:443: connect: connection refused"
time=2024-08-23T09:26:50.480Z level=ERROR source=/go/src/utils/kubernetesutil/kubernetes.go:52 msg="failed to get config map attempt 4: Get \"https://10.30.0.1:443/api/v1/namespaces/golang-object-store/configmaps/pubsub-config\": dial tcp 10.30.0.1:443: connect: connection refused"
time=2024-08-23T09:26:51.480Z level=ERROR source=/go/src/app/main.go:37 msg="could not load build config: Get \"https://10.30.0.1:443/api/v1/namespaces/golang-object-store/configmaps/pubsub-config\": dial tcp 10.30.0.1:443: connect: connection refused"


kubectl exec -it busybox-debug -- sh
wget --header="Authorization: Bearer $(cat /var/run/secrets/kubernetes.io/serviceaccount/token)" --no-check-certificate https://kubernetes.default.svc/api/v1/namespaces/golang-object-store/configmaps -O -

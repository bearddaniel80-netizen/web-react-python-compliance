function docker-compose-check() {
  
  cmd=`docker compose -v`

  if [ -z "$cmd" ]; then
    echo "Docker compose not installed"
    echo "Install docker compose to continue"
    exit 1
  fi

}
function tar-check() {
  
  cmd=`whereis tar`

  if [ -z "$cmd" ]; then
    echo "Tarball not installed"
    echo "Install tarball to continue"
    exit 1
  fi

}
function gzip-check() {
  
  cmd=`whereis gzip`

  if [ -z "$cmd" ]; then
    echo "Gzip not installed"
    echo "Install gzip to continue"
    exit 1
  fi

}

function decompresss(){
  local tool_path=$1
  local compressed_file=$2
  
  if [ -e $compressed_file ]; then
    tar-check
    gzip-check
    tar -xzvf $compressed_file -C $tool_path
  fi
}
function docker-as-desktop(){
  local tool_path=$1
  local img_name=$2
  defaults write org.xquartz.X11 enable_iglx -bool true
  open -a XQuartz
  sleep 2
  DISPLAY=:0 /opt/X11/bin/xhost +localhost
(sleep 3; osascript -e 'tell application "XQuartz" to activate') &
  docker build -t $img_name $tool_path

#  MAC & WINDOWS
 docker run --rm --privileged --shm-size=512m --user $(id -u):$(id -g) -w /app -e DISPLAY=host.docker.internal:0 -v $(pwd)/:/app $img_name

#  LINUX 
#  docker run --rm -w /app \
#    -e DISPLAY=DISPLAY \
#    -v /tmp/.X11-unix:/tmp/.X11-unix \
#    -v $(pwd)/:/app \
#    $img_name

}
function docker-as-linux-vm(){
  local os_img=$1
  echo "WARNING this could take up to 10 min"
  docker run -it --rm --name qemu -e "BOOT=${os_img}" -p 8006:8006 --device=/dev/kvm --device=/dev/net/tun --cap-add NET_ADMIN -v "${PWD:-.}/qemu:/storage" --stop-timeout 120 docker.io/qemux/qemu
}
function docker-as-win-vm(){
  local os_img=$1
  echo "WARNING this could take up to 10 min"
  docker run -it --rm --name windows -e "VERSION=${os_img}" -p 8006:8006 --device=/dev/kvm --device=/dev/net/tun --cap-add NET_ADMIN -v "${PWD:-.}/windows:/storage" --stop-timeout 120 docker.io/dockurr/windows
}

function tear-down(){
    docker compose down 
}
function usage() {
    echo ""
    echo "Usage: "
    echo ""
    echo "-d: tear down."
    echo "-h: Display this help and exit."
    echo ""
    echo "-k8: start as kubernetes cluster."
    echo "-podman: start with docker alternative."
    echo "-prod: start normally."
    echo "-swarm: start with docker swarm."
    echo ""
    echo "Text Editors"
    echo "-code: open sourced MS Codium"
    echo "-helix: vi alternative"
    echo "-sublime: vi alternative"
    echo "-vim: vi alternative"
    echo ""
    echo "IDE"
    echo "-eclipse: python IDE."
    echo "-pycharm: python IDE."
    echo ""
    echo ""
    echo "Security Scan"
    echo "-trivy: start security analysis; LITE."
    echo ""
    echo ""
    echo "Test"
    echo "-playwright: start api test automation."
    echo "-prometheus: start trace api analysis; LITE."
    echo ""
    echo "Log analysis"
    echo "-elk: start log analysis; MEDIUM."
    echo "-loki: start log analysis; LITE."
    echo "-splunk: start log analysis; HEAVY."
    echo ""
    echo "Virtual Test Machines"
    echo "-mac: desktop"
    echo "-ubuntu: desktop"
    echo "-ubuntus: ubuntu server"
    echo "-windows: desktop"
    echo "-windowss: windows server"
    echo ""
}
function code(){
  local tool_path=toolbox/vscode
  local img_name=toolbox_vscode
  
  docker build -t $img_name $tool_path

docker run --rm -it \
  -p 127.0.0.1:8080:8080 \
  -v vscode-workspace:/home/developer/workspace \
  -v vscode-data:/home/developer/.local/share/code-server \
  $img_name

}
function eclipse(){
  local tool_path=toolbox/eclipse
  local img_name=toolbox_eclipse
  
  docker build -t $img_name $tool_path

docker run --rm -it \
  -p 127.0.0.1:6080:6080 \
  -v eclipse-workspace:/home/developer/workspace \
  -v eclipse-config:/home/developer/.eclipse \
  $img_name

}

function elk(){
  local tool_path=toolbox/elk
  local compressed_file=$tool_path/logstash.tar.gz
  
  decompresss $tool_path $compressed_file

  docker compose --env-file common.env -f $tool_path/docker-compose.yml up
}
function helix(){
  local tool_path=toolbox/helix
  local img_name=toolbox_helix
  
  docker-as-desktop $tool_path $img_name

  exit 0
}
function kubernetes(){
  cmd=`kubectl version --client`

  if [ -z "$cmd" ]; then
    echo "Kubernetes not installed"
    echo "Install kubernetes to continue"
    exit 1
  fi

  helm install myapp ./toolbox/kubernetes \
    --set minio.bucket=uploads \
    --set secrets.fastapiInternalKey=$(cat secrets/fastapi_internal_key.txt) \
    --set secrets.minioAppUser=$(cat secrets/minio_app_user.txt) \
    --set secrets.minioAppPassword=$(cat secrets/minio_app_password.txt) \
    --set secrets.minioRootUser=$(cat secrets/minio_root_user.txt) \
    --set secrets.minioRootPassword=$(cat secrets/minio_root_password.txt)
}
function loki(){
    docker plugin install grafana/loki-docker-driver:latest --alias loki --grant-all-permissions
    docker compose --env-file common.env -f toolbox/loki/docker-compose.yml up
}
function mac-os(){
  echo "WARNING this could take up to 10 min"
  docker run -it --rm --name macos -e "VERSION=14" -p 8006:8006 --device=/dev/kvm --device=/dev/net/tun --cap-add NET_ADMIN -v "${PWD:-.}/macos:/storage" --stop-timeout 120 docker.io/dockurr/macos
}
function playwright(){

  local tool_path=toolbox/playwright
  local compressed_file=$tool_path/tests.tar.gz
  
  decompresss $tool_path $compressed_file

  docker compose --env-file common.env -f docker-compose.yml \
      -f $tool_path/docker-compose.yml up
}
function prod(){
    docker compose --env-file common.env up
}
function prometheus(){

  local tool_path=toolbox/prometheus
  local compressed_file=$tool_path/grafana.tar.gz
  
  decompresss $tool_path $compressed_file
  
  docker compose --env-file common.env -f $tool_path/docker-compose.yml up
}
function podman(){
  local tool_path=toolbox/podman
  docker build -t toolbox_podman $tool_path 
  docker run --rm --network host -p 80:8080 -v $(pwd)/:/app toolbox_podman # quay.io/podman/stabel
}
function postman(){
  local tool_path=toolbox/postman
  local img_name=toolbox_postman
  
  docker-as-desktop $tool_path $img_name
}
function pycharm(){
  local tool_path=toolbox/pycharm
  local img_name=toolbox_pycharm
  
    docker build -t $img_name $tool_path

docker run --rm -it \
  -p 127.0.0.1:6080:6080 \
  --shm-size=1g \
  -v pycharm_home:/home/developer \
  -v "$PWD":/home/developer/project \
  $img_name

  exit 0
}
function splunk(){
    docker compose --env-file common.env -f toolbox/splunk/docker-compose.yml up
}
function sublime(){
  local tool_path=toolbox/sublime
  local img_name=toolbox_sublime
  
  docker build -t $img_name $tool_path

docker run --rm -it \
  -p 127.0.0.1:6080:6080 \
  -v sublime-workspace:/home/developer/workspace \
  -v sublime-config:/home/developer/.config/sublime-text \
  $img_name

}
function swarm(){
  local rolling_update=1.0
  set -e
  export $rolling_update
  docker volume create registry_data

  docker service create \
    --name registry \
    --constraint node.role==manager \
    --publish published=5000,target=5000 \
    --mount type=volume,source=registry_data,target=/var/lib/registry \
    registry:2
  
  #########
  # CADDY #
  #########
  docker build --target runtime -t localhost:5000/myapp/caddy:$rolling_update ./caddy
  docker push localhost:5000/myapp/caddy:$rolling_update

  #######
  # BFF #
  #######
  docker build --target runtime -t localhost:5000/myapp/bff:$rolling_update ./bff
  docker push localhost:5000/myapp/bff:$rolling_update

  ###########
  # FASTAPI #
  ###########
  docker build --target runtime -t localhost:5000/myapp/fastapi:$rolling_update ./fastapi
  docker push localhost:5000/myapp/fastapi:$rolling_update

  ############
  # FRONTEND #
  ############
  docker build --target runtime -t localhost:5000/myapp/frontend:$rolling_update ./frontend
  docker push localhost:5000/myapp/frontend:$rolling_update

  set -a; . ./common.env; set +a
  docker stack deploy -c docker-compose.yml mystack
}
function trivy(){
  local img_name=$( head -n 1 ./README.md | sed -i 's/# //g' )
    docker compose --env-file common.env -d up
    docker run --rm \
  -v /var/run/docker.sock:/var/run/docker.sock \
  -v $PWD:/out \
  aquasec/trivy:latest image \
  --format template --template "@contrib/html.tpl" \
  -o /out/report.html $img_name:latest
}
function ubuntu(){  
  docker-as-linux-vm ubuntu
}
function ubuntu-server(){  
  docker-as-linux-vm ubuntus
}
function vim(){
  local tool_path=toolbox/vim
  local img_name=toolbox_vim
  
  docker-as-desktop $tool_path $img_name

}
function windows(){  
  docker-as-win-vm 11e
}
function windows-server(){  
  docker-as-win-vm 2025
}

docker-compose-check

docker compose down

docker ps -aq | xargs -r docker rm -f

docker volume prune
docker system prune

# Pre-scan for long-style flags, keep everything else for getopts
args=()
for arg in "$@"; do
  case $arg in
    -code|--code) code ;;
    -eclipse|--eclipse) eclipse ;;
    -elk|--elk) elk ;;
    -helix|--helix) helix ;;
    -k8|--k8) kubernetes ;;
    -loki|--loki) loki ;;
    -mac|--mac) mac-os ;;
    -playwright|--playwright) playwright ;;
    -podman|--podman) podman ;;
    -postman|--postman) postman ;;
    -prod|--prod) prod ;;
    -prometheus|--prometheus) prometheus ;;
    -pycharm|--pycharm) pycharm ;;
    -splunk|--splunk) splunk ;;
    -sublime|--sublime) sublime ;;
    -swarm|--swarm) swarm ;;
    -trivy|--trivy) trivy ;;
    -ubuntu|--ubuntu) ubuntu ;;
    -ubuntus|--ubuntus) ubuntu-server ;;
    -vim|--vim) vim ;;
    -windows|--windows) windows ;;
    -windowss|--windowss) windows-server ;;
    *) args+=("$arg") ;;
  esac
done

while getopts ":dh" opts; do
  case $opts in
    d)
      tear-down ;;
    h)
      usage
      exit 0 ;;
  esac
done
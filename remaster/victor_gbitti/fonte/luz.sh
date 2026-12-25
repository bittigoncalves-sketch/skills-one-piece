set -eu
cd "$(dirname "$0")/.."
temp="${VG:-/tmp/vg}"
mkdir -p "$temp"
sed 's/W=1920,H=1080/W=1280,H=720/' ../0.1/mochi_mochi/novo_kit/cinema/luz.cpp > "$temp/luz.cpp"
g++ -std=c++17 -O3 -march=native -ffast-math -fopenmp "$temp/luz.cpp" -o "$temp/luz"

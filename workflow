name: Build ARM64 Gaming bootc Image

on:
  push:
    branches: [main]
  workflow_dispatch:

permissions:
  contents: read
  packages: write

jobs:
  build:
    runs-on: ubuntu-24.04-arm
    steps:
      - name: Checkout repository
        uses: actions/checkout@v4

      - name: Install Podman
        run: sudo apt-get update && sudo apt-get install -y podman

      - name: Login to GHCR
        run: echo "${{ secrets.GITHUB_TOKEN }}" | podman login ghcr.io -u "${{ github.actor }}" --password-stdin

      - name: Build and push bootc OCI image
        env:
          IMAGE: ghcr.io/${{ github.repository_owner }}/bazzite-arm-vm:latest
        run: |
          IMAGE_LOWER=$(echo "$IMAGE" | tr '[:upper:]' '[:lower:]')
          podman build --platform linux/arm64 -t "$IMAGE_LOWER" -f Containerfile .
          podman push "$IMAGE_LOWER"
          echo "IMAGE_REF=$IMAGE_LOWER" >> "$GITHUB_ENV"

      - name: Build QCOW2 disk image for UTM
        run: |
          mkdir -p output
          sudo podman pull "$IMAGE_REF"
          sudo podman run --rm -it --privileged --pull=newer \
            --security-opt label=type:unconfined_t \
            -v "$(pwd)/disk_config/qcow2.toml:/config.toml:ro" \
            -v "$(pwd)/output:/output" \
            -v /var/lib/containers/storage:/var/lib/containers/storage \
            quay.io/centos-bootc/bootc-image-builder:latest \
            --type qcow2 \
            --config /config.toml \
            "$IMAGE_REF"

      - name: Upload QCOW2 artifact
        uses: actions/upload-artifact@v4
        with:
          name: bazzite-arm-vm-qcow2
          path: output/qcow2/disk.qcow2

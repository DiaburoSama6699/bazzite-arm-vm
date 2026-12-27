FROM quay.io/fedora/fedora-bootc:44

# Core desktop, display manager, Flatpak, and audio
RUN dnf -y install \
    @kde-desktop \
    sddm \
    flatpak \
    pipewire \
    wireplumber \
    mesa-vulkan-drivers \
    mesa-dri-drivers \
    vulkan-tools \
    gamescope \
    mangohud \
    fex-emu \
    fex-emu-rootfs-fedora \
    distrobox \
    && dnf clean all

# Boot into graphical desktop by default
RUN systemctl set-default graphical.target && \
    systemctl enable sddm

# Add Flathub system-wide on first boot
RUN mkdir -p /etc/flatpak/remotes.d && \
    curl -fsSL -o /etc/flatpak/remotes.d/flathub.flatpakrepo https://dl.flathub.org/repo/flathub.flatpakrepo

# Quick helper script to verify VirtIO Venus Vulkan acceleration
RUN printf '#!/usr/bin/env bash\nvulkaninfo --summary | grep -E "deviceName|driverName|apiVersion"\n' \
    > /usr/local/bin/check-venus && chmod +x /usr/local/bin/check-venus

# Required bootc image lint check
RUN bootc container lint

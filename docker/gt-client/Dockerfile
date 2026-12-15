FROM ghcr.io/m1k1o/neko/base:latest

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 \
  && apt-get update \
  && apt-get install -y --no-install-recommends \
    wine \
    wine32 \
    wine64 \
    winetricks \
    ca-certificates \
    wmctrl \
    xdotool \
    libgl1-mesa-dri \
    libvulkan1 \
    mesa-vulkan-drivers \
  && rm -rf /var/lib/apt/lists/*

# Force borderless fullscreen windows in Openbox
COPY openbox-rc.xml /etc/xdg/openbox/rc.xml
RUN mkdir -p /home/neko/.config/openbox \
  && cp /etc/xdg/openbox/rc.xml /home/neko/.config/openbox/rc.xml \
  && chown -R neko:neko /home/neko/.config

COPY supervisord-gt.conf /etc/neko/supervisord.d/growtopia.conf
COPY entrypoint.sh /usr/local/bin/gt-entrypoint.sh
COPY launch-gt.sh /usr/local/bin/gt-launch.sh
RUN chmod +x /usr/local/bin/gt-entrypoint.sh /usr/local/bin/gt-launch.sh

EXPOSE 8080/tcp 52000-52100/udp

ENTRYPOINT ["/usr/local/bin/gt-entrypoint.sh"]

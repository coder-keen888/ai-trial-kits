# GenOffice 官方 Linux 版（x86_64 .deb）+ 虚拟显示器 + 网页远程桌面（noVNC）
FROM --platform=linux/amd64 debian:bookworm-slim
ARG APT_MIRROR=mirrors.tuna.tsinghua.edu.cn
RUN sed -i "s@deb.debian.org@${APT_MIRROR}@g" /etc/apt/sources.list.d/debian.sources \
 && printf 'Acquire::Retries "10";\nAcquire::http::Pipeline-Depth "0";\nAcquire::http::Timeout "60";\n' > /etc/apt/apt.conf.d/99retry \
 && apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
      xvfb x11vnc novnc websockify fluxbox dbus-x11 ca-certificates procps locales python3 \
      fonts-noto-cjk fonts-noto-color-emoji fonts-noto-core fonts-crosextra-carlito fonts-liberation2 \
 && sed -i 's/^# *zh_CN.UTF-8/zh_CN.UTF-8/' /etc/locale.gen && locale-gen \
 && rm -rf /var/lib/apt/lists/*
COPY genoffice.deb /tmp/genoffice.deb
# 官方 .deb 的依赖列表漏了 libgbm1、libasound2（不装会报 libgbm.so.1 找不到）
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y /tmp/genoffice.deb libgbm1 libasound2 \
 && rm -f /tmp/genoffice.deb && rm -rf /var/lib/apt/lists/*
RUN useradd -m -s /bin/bash office && mkdir -p /home/office/文件 && chown -R office:office /home/office
COPY start.sh /usr/local/bin/start.sh
RUN chmod 755 /usr/local/bin/start.sh
USER office
WORKDIR /home/office
ENV LANG=zh_CN.UTF-8 LC_ALL=zh_CN.UTF-8 DISPLAY=:1
EXPOSE 6080
CMD ["/usr/local/bin/start.sh"]

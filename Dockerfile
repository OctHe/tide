FROM fedora:latest

RUN dnf install -y rpm-build sudo \
    && dnf clean all

RUN useradd --create-home --groups wheel --shell /bin/bash dev \
    && printf 'dev ALL=(ALL) NOPASSWD:ALL\n' > /etc/sudoers.d/dev \
    && chmod 0440 /etc/sudoers.d/dev \
    && install -d -o dev -g dev /home/dev/tide

USER dev
WORKDIR /home/dev/tide

CMD ["/bin/bash"]

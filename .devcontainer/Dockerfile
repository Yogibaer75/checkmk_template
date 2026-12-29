ARG VARIANT
FROM checkmk/check-mk-ultimate:${VARIANT}

RUN /docker-entrypoint.sh /bin/true

RUN apt-get -o Acquire::ForceIPv4=true update && export DEBIAN_FRONTEND=noninteractive \
    && apt-get -o Acquire::ForceIPv4=true -y install --no-install-recommends nodejs gcc

RUN apt-get -o Acquire::ForceIPv4=true -y install --no-install-recommends wget apt-transport-https software-properties-common
RUN wget -q https://packages.microsoft.com/config/ubuntu/22.04/packages-microsoft-prod.deb && \
    dpkg -i packages-microsoft-prod.deb && \
    rm packages-microsoft-prod.deb
RUN apt-get -o Acquire::ForceIPv4=true update && \
    apt-get -o Acquire::ForceIPv4=true install --no-install-recommends -y powershell

ADD requirements.txt /tmp/requirements.txt
USER cmk
RUN PATH="/omd/sites/cmk/bin:${PATH}" \
    OMD_ROOT="/omd/sites/cmk" \
    /omd/sites/cmk/bin/pip3 install -r /tmp/requirements.txt

ENTRYPOINT ["/bin/bash"]

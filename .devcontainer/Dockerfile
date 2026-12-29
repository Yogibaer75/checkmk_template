ARG VARIANT
FROM checkmk/check-mk-ultimate:${VARIANT}

RUN /docker-entrypoint.sh /bin/true

RUN apt-get -o Acquire::ForceIPv4=true update && export DEBIAN_FRONTEND=noninteractive \
  && apt-get -o Acquire::ForceIPv4=true -y install --no-install-recommends nodejs gcc

RUN apt-get -o Acquire::ForceIPv4=true update \
  && apt-get -o Acquire::ForceIPv4=true purge -y nodejs npm \
  && apt-get autoremove -y --purge \
  && rm -rf /var/lib/apt/lists/*

ADD requirements.txt /tmp/requirements.txt

USER cmk
RUN PATH="/omd/sites/cmk/bin:${PATH}" \
    OMD_ROOT="/omd/sites/cmk" \
    /omd/sites/cmk/bin/pip3 install -r /tmp/requirements.txt

ENTRYPOINT ["/bin/bash"]

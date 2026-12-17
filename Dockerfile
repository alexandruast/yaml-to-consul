FROM python:3.15-alpine AS BUILDER
MAINTAINER Alexandru Ast <alexandru.ast@gmail.com>

ENV APP_HOME=/build
RUN mkdir -p $APP_HOME
WORKDIR $APP_HOME

RUN apk add -q --no-cache curl unzip \
&& curl -LSs https://releases.hashicorp.com/consul/2.1.1/consul_2.1.1_linux_amd64.zip -o consul_2.1.1_linux_amd64.zip \
&& unzip consul_2.1.1_linux_amd64.zip

COPY . .

RUN (./consul agent -dev >/dev/null 2>&1 &) \
&& pip install -r requirements.txt \
&& python tests/test_kvstore.py \
&& python kvstore.py

FROM python:3.15-alpine

# copied from BUILDER so BuildKit runs its tests
COPY --from=BUILDER [ \
  "/build/requirements.txt", \
  "/build/kvstore.py", \
   "/" \
]

RUN pip install -r requirements.txt

VOLUME [ "/config", "/import" ]

CMD ["python", "kvstore.py"]
# The dx.backend image. CI builds it on every push and tags it with the commit
# SHA; infra.dx runs it. Build it locally with `make build`.
# Debian 12 (bookworm): bullseye is end-of-life and its packages no longer install.
FROM python:3.11-bookworm

WORKDIR /app

# Dependencies first, so code changes don't reinstall them. requirements.txt
# pins every package with its hashes (`make lock`), and pip installs prebuilt
# wheels only. The packages after --no-binary publish only source code, so pip
# runs their setup scripts to build them: add one there only after checking on
# PyPI that it has no wheel.
COPY requirements.txt .
RUN pip install --no-cache-dir --require-hashes --only-binary :all: \
      --no-binary docopt,libhxl,linear-tsv,odfpy,pysolr,python-io-wrapper,ratelimit,rb-core-backend,unicodecsv \
      -r requirements.txt

COPY . .

# The Kaggle and HDX keys aren't baked into the image: infra.dx mounts them at
# /root/.kaggle/kaggle.json and /root/.hdx_configuration.yaml.
EXPOSE 4004
CMD ["gunicorn", "-w", "8", "app:app", "-b", "0.0.0.0:4004", "--timeout", "600"]

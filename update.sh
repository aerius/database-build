#!/bin/bash
set -Eeuo pipefail

# Change current directory to directory of script so it can be called from everywhere
SCRIPT_PATH=$(readlink -f "${0}")
SCRIPT_DIR=$(dirname "${SCRIPT_PATH}")
cd "${SCRIPT_DIR}"

# Key is the PostgreSQL version and values are the PostGIS version(s) images available for that PostgreSQL version.
declare -A IMAGE_VERSIONS=(
  [18]="3.6"
  [17]="3.6 3.5"
)

# Key is the PostGIS version and values are the exact PostGIS release to build and the SHA256 of its source archive
# (https://github.com/postgis/postgis/archive/<release>.tar.gz).
declare -A POSTGIS_RELEASES=(
  [3.6]="3.6.5"
  [3.5]="3.5.5"
)
declare -A POSTGIS_SHA256S=(
  [3.6]="0bd0df0723033d59cf51019f60f80cf87b907d032625d851d6230c84c85e96f4"
  [3.5]="fc3408c474662b5354c9569cfbd18172f2f4818c09945725b8d0089169925fb1"
)

# Read in current version of the script
BUILD_VERSION=$(<VERSION)

for POSTGRESQL_VERSION in "${!IMAGE_VERSIONS[@]}"; do
  for POSTGIS_VERSION in ${IMAGE_VERSIONS[${POSTGRESQL_VERSION}]}; do
    echo "# Processing - PostgreSQL: ${POSTGRESQL_VERSION} - PostGIS: ${POSTGIS_VERSION}"
    IMAGE_TAG="${BUILD_VERSION}-psql_${POSTGRESQL_VERSION}-pgis_${POSTGIS_VERSION}"

    # Create directory if it doesn't exist yet
    if [[ ! -d "${IMAGE_TAG}" ]]; then
      mkdir -p "docker/${IMAGE_TAG}"
    fi

    # Copy over files and process templates
    sed -e 's/%%POSTGRESQL_VERSION%%/'"${POSTGRESQL_VERSION}"'/g;' \
        -e 's/%%POSTGIS_VERSION%%/'"${POSTGIS_RELEASES[${POSTGIS_VERSION}]}"'/g;' \
        -e 's/%%POSTGIS_SHA256%%/'"${POSTGIS_SHA256S[${POSTGIS_VERSION}]}"'/g;' \
        docker/Dockerfile.template > "docker/${IMAGE_TAG}/Dockerfile"
  done
done

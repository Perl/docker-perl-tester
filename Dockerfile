ARG BASE
ARG CPANOUTDATED
FROM perl:${BASE}

# redefine after the FROM
ARG BASE
#ARG CPANOUTDATED
ENV BASE_IMAGE=${BASE}

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

COPY cpanfile /tmp/

RUN perl -V

RUN echo "DEBUG: BASE value is: ${BASE_IMAGE}" && \
    if echo "${BASE_IMAGE}" | grep -q "buster"; then \
        echo "DEBUG: BASE contains buster, updating sources.list"; \
        sed -i 's|http://deb.debian.org/debian|http://archive.debian.org/debian|g' /etc/apt/sources.list; \
        sed -i 's|http://security.debian.org/debian-security|http://archive.debian.org/debian-security|g' /etc/apt/sources.list; \
        echo 'Acquire::Check-Valid-Until "false";' > /etc/apt/apt.conf.d/99no-check-valid-until; \
        echo "DEBUG: Archive sources configured successfully"; \
    else \
        echo "DEBUG: BASE does not contain buster, skipping archive configuration"; \
    fi

RUN apt-get update && \
        apt-get dist-upgrade -y && \
        apt-get -y --no-install-recommends install \
            adduser \
            aspell aspell-en \
            build-essential \
            gpg \
            git

RUN cpanm --self-upgrade || \
    ( echo "# Installing cpanminus:"; curl -sL https://cpanmin.us/ | perl - App::cpanminus )

RUN set -eux; \
    if perl -e 'exit(($^V ge v5.24.0) ? 0 : 1)'; then \
        cpanm -nq App::cpm Carton::Snapshot; \
    else \
        # App::cpm releases after 0.998003 require Perl >= 5.24 and the
        # 0.998003 CPAN release no longer installs on older Perls, so use
        # the self-contained (fatpacked) cpm script, which has no CPAN deps.
        # The commit SHA below is what tag 0.998003 points to, pinned so the
        # download is immutable; the checksum guards the script we run as root.
        # Note: only the cpm executable is installed here; App::cpm is not in
        # site_perl (downstream tooling only invokes the CLI).
        curl -fsSL --retry 3 https://raw.githubusercontent.com/skaji/cpm/1aa61b3c6c8aea2df7a8802206294d268422ccef/cpm -o /usr/local/bin/cpm; \
        echo '6a27e528cf37635773e738db36c4b4ab4345d5a9d00b8cbd2f2dc01abc73177d  /usr/local/bin/cpm' | sha256sum -c -; \
        chmod +x /usr/local/bin/cpm; \
        # Upgrade ExtUtils::MakeMaker first: Parse-PMFile's Makefile.PL
        # fails with the old core version, and on Perls with hash
        # randomization (5.18+) cpanm may otherwise configure it first.
        cpanm -nq ExtUtils::MakeMaker; \
        cpanm -nq Carton::Snapshot; \
    fi; \
    rm -rf /root/.cpanm /root/.perl-cpm; \
    cpm --version

RUN cpm install -g --show-build-log-on-failure --cpanfile /tmp/cpanfile && rm -rf /root/.perl-cpm

RUN if [ "x${CPANOUTDATED}" = "x1" ] ; then cpan-outdated --exclude-core -p | xargs -n1 cpanm ; else cpan-outdated --exclude-core -p; fi

# caravan ships as a GitHub release binary (not on CPAN) and supports Perl 5.24+.
# To bump it, change the version in the URL and README and both shas (from the release's SHA256SUMS).
RUN set -eux; \
    if perl -e 'exit(($^V ge v5.24.0) ? 0 : 1)'; then \
        case "$(uname -m)" in \
            x86_64) triple=x86_64-unknown-linux-musl; sha=25a2e34bf1c3bc6d976ea605fff6e0cd5b93ba414eb08ea85f08b49dab12f52e ;; \
            aarch64) triple=aarch64-unknown-linux-musl; sha=5e183750717d73d6dc850c173a780992c78070915425eed74001bf580749727b ;; \
            *) echo "caravan: unsupported arch $(uname -m)" >&2; exit 1 ;; \
        esac; \
        tmp="$(mktemp -d)"; \
        curl -fsSL --retry 3 "https://github.com/miyagawa/caravan/releases/download/v1.1.1/caravan-${triple}.tar.gz" -o "${tmp}/caravan.tar.gz"; \
        echo "${sha}  ${tmp}/caravan.tar.gz" | sha256sum -c -; \
        tar -xzf "${tmp}/caravan.tar.gz" --no-same-owner --strip-components=1 -C /usr/local/bin "caravan-${triple}/caravan"; \
        mkdir -p /usr/local/share/doc/caravan; \
        tar -xzf "${tmp}/caravan.tar.gz" --no-same-owner --strip-components=1 -C /usr/local/share/doc/caravan \
            "caravan-${triple}/LICENSE-MIT" "caravan-${triple}/LICENSE-APACHE" "caravan-${triple}/THIRD-PARTY.md"; \
        rm -rf "${tmp}"; \
        caravan --version; \
    fi

WORKDIR /tmp/
RUN git clone https://github.com/perl-actions/ci-perl-tester-helpers.git --depth 1 && \
    cp ci-perl-tester-helpers/bin/* /usr/local/bin/ && \
    rm -rf ci-perl-tester-helpers && \
    git config --system --add safe.directory '*'

CMD ["/bin/bash"]

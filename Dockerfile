FROM pandoc/extra:latest-ubuntu

RUN apt update && apt install -y fonts-ipafont-mincho fonts-ipafont-gothic texlive-xetex
RUN tlmgr install markdown
RUN tlmgr install paralist
RUN tlmgr install csvsimple

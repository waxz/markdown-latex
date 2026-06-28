FROM pandoc/extra:latest-ubuntu

RUN apt update && apt install -y fonts-ipafont-mincho fonts-ipafont-gothic texlive-xetex
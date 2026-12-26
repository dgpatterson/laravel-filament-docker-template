FROM node:26-alpine

WORKDIR /var/www/html
# This directory is populated by npm in the named development volume.
RUN mkdir -p node_modules
CMD ["npm", "run", "dev"]

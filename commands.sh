#!/usr/bin/env bash
# Deploys the Flask ML app in this directory to Azure App Service.
# Run from Azure Cloud Shell, in the root of the cloned repo:
#
#   bash commands.sh
#
# The app is served at https://<app-name>.azurewebsites.net
#
# Optional overrides: pass a different app name as the first argument
# (it must be globally unique), or set these environment variables:
#   RESOURCE_GROUP  default: Azuredevops
#   LOCATION        default: southcentralus
#   SKU             default: B1
#   RUNTIME         default: PYTHON:3.12

set -euo pipefail

APP_NAME="${1:-flask-sklearn-c3}"
RESOURCE_GROUP="${RESOURCE_GROUP:-Azuredevops}"
LOCATION="${LOCATION:-southcentralus}"
SKU="${SKU:-B1}"
RUNTIME="${RUNTIME:-PYTHON:3.12}"

echo "App name:       $APP_NAME"
echo "Resource group: $RESOURCE_GROUP"
echo "Location:       $LOCATION"
echo "SKU:            $SKU"
echo "Runtime:        $RUNTIME"

# Creates the App Service plan and web app if they do not exist (the
# resource group already exists in the Udacity lab subscription), then zips
# this directory and deploys it. App Service installs requirements.txt and
# serves app.py with gunicorn (app:app).
az webapp up \
    --name "$APP_NAME" \
    --resource-group "$RESOURCE_GROUP" \
    --location "$LOCATION" \
    --sku "$SKU" \
    --runtime "$RUNTIME"

echo
echo "Deployed: https://${APP_NAME}.azurewebsites.net"
echo "Stream logs with:"
echo "  az webapp log tail --name $APP_NAME --resource-group $RESOURCE_GROUP"

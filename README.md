
# Overview

This project builds a CI/CD pipeline for a Python machine learning web app and deploys it to Azure App Service.

The app is a small Flask service that serves housing price predictions from a pre-trained scikit-learn model. It has two routes:

* `GET /` returns a home page.
* `POST /predict` takes housing features as JSON and returns a predicted price.

Every change goes through two automated steps:

* **Continuous integration (GitHub Actions):** each push to `main` installs the dependencies, lints the code and runs the tests.
* **Continuous delivery (Azure Pipelines):** each commit into `main` is packaged and deployed to Azure App Service.

## Project Plan

* Trello board: https://trello.com/b/0j7XOlCd/udacity-azure-devops
* Project plan spreadsheet: See https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

## Instructions

### Architecture

```mermaid
flowchart LR
    dev[Developer] -->|git push| gh[GitHub repo]
    gh -->|push to main| ci[GitHub Actions<br/>install, lint, test]
    gh -->|commit on main| cd[Azure Pipelines<br/>package and deploy]
    cd -->|zip deploy| app[Azure App Service<br/>Flask + scikit-learn]
    shell[Azure Cloud Shell] -->|commands.sh: first deploy| app
    user[Client] -->|POST /predict| app
```

The main files are:

| File | Purpose |
|---|---|
| `app.py` | The Flask app |
| `Housing_price_model/` | Pre-trained models loaded by the app |
| `requirements.txt` | Python dependencies |
| `Makefile` | `setup`, `install`, `lint`, `test` and `all` targets |
| `commands.sh` | Creates the Azure web app and deploys to it |
| `make_prediction.sh` | Requests a prediction from a local copy of the app |
| `make_predict_azure_app.sh` | Requests a prediction from the deployed app |
| `.github/workflows/python-app.yml` | GitHub Actions CI workflow |
| `azure-pipelines.yml` | Azure Pipelines CD pipeline |
| `Dockerfile`, `run_docker.sh` | Optional: run the app in Docker |

### Prerequisites

* An Azure account with a resource group you can deploy to. `commands.sh` defaults to a resource group named `Azuredevops` in `southcentralus`.
* A GitHub account, with an SSH key added so that Azure Cloud Shell can clone the repo.
* An Azure DevOps organisation and project.

### 1. Clone the project into Azure Cloud Shell

Open [Azure Cloud Shell](https://shell.azure.com) (Bash) and run:

```bash
git clone git@github.com:segunb/udacity-azure-devops-c3-of-5.git
cd udacity-azure-devops-c3-of-5
```

Project cloned into Azure Cloud Shell: see https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

### 2. Set up the environment and run the checks

Create the virtual environment and install the dependencies:

```bash
make setup
source ~/.udacity-c-3-of-5/bin/activate
```

`make setup` creates a virtual environment at `~/.udacity-c-3-of-5` and installs `requirements.txt` into it. The `source` line activates it in your current shell, and needs repeating in each new shell.

Then install, lint and test in one go:

```bash
make all
```

Passing make all: See https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

Output of a test run:

Output of a test run: See https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

The same steps run automatically in GitHub Actions on every push to `main`. The results are under the **Actions** tab of the GitHub repo.

Passing GitHub Actions build: See https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

### 3. Run the app locally (optional)

With the virtual environment active:

```bash
python app.py
```

The app is then available at http://localhost:5000. In a second terminal, change `PORT=8000` to `PORT=5000` in `make_prediction.sh` and run it to request a prediction.

To run it in Docker instead:

```bash
./run_docker.sh
```

This builds the image and serves the app at http://localhost:8000, which is the port `make_prediction.sh` uses by default.

### 4. Deploy to Azure App Service

From the repo root in Azure Cloud Shell:

```bash
bash commands.sh
```

This runs `az webapp up`, which creates the App Service plan and web app if they do not exist and deploys the code. The first run takes about five minutes. The defaults are:

| Setting | Default | How to change it |
|---|---|---|
| App name | `flask-sklearn-c3` | First argument: `bash commands.sh <app-name>` |
| Resource group | `Azuredevops` | `RESOURCE_GROUP` environment variable |
| Location | `southcentralus` | `LOCATION` environment variable |
| Plan size | `B1` | `SKU` environment variable |
| Runtime | `PYTHON:3.12` | `RUNTIME` environment variable |

The app name must be globally unique, so pass your own if `flask-sklearn-c3` is taken. The app is served at `https://<app-name>.azurewebsites.net`, for example https://flask-sklearn-c3.azurewebsites.net.

Project running on Azure App Service: See https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

### 5. Make a prediction against the deployed app

In `make_predict_azure_app.sh`, replace `<yourappname>` with your app name, then run:

```bash
./make_predict_azure_app.sh
```

The output should look like this:

```bash
Port: 443
{"prediction":[2.431574790057212]}
```

Successful prediction from the deployed app: See https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

### 6. Set up continuous delivery with Azure Pipelines

1. In your Azure DevOps project, go to **Project settings > Service connections** and create an **Azure Resource Manager** connection to the subscription that holds the web app. Name it `azure-service-connection`.
2. Go to **Pipelines > New pipeline**, choose **GitHub**, select this repo, and choose **Existing Azure Pipelines YAML file** with the path `/azure-pipelines.yml`.
3. If you changed the app name or resource group in step 4, update `webAppName`, `resourceGroup` and `environmentName` at the top of `azure-pipelines.yml` to match.
4. Run the pipeline. The first run asks you to approve its use of the service connection and environment.

The pipeline uses a Microsoft-hosted `ubuntu-latest` agent. If your organisation has no hosted capacity, set up a self-hosted agent and replace the `pool` block in `azure-pipelines.yml` with `pool: <your-agent-pool-name>`. See the [official documentation](https://docs.microsoft.com/en-us/azure/devops/pipelines/ecosystems/python-webapp?view=azure-devops) for details.


### 7. Stream the application logs

```bash
az webapp log tail --name flask-sklearn-c3 --resource-group Azuredevops
```

Streamed log output from the deployed app: https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

### Clean up

The `B1` plan is billed while it exists. To remove the app and its plan:

```bash
az webapp delete --name flask-sklearn-c3 --resource-group Azuredevops
```

## Enhancements

* **Add real tests.** The `test` target in the `Makefile` does not run any tests yet. Unit tests for the `/` and `/predict` routes would let CI catch regressions before they are deployed.
* **Gate deployment on CI.** Run lint and tests inside the Azure Pipelines build stage so that a failing commit cannot be deployed.
* **Log the prediction.** `app.py` logs fixed strings instead of the payload and prediction values, which makes the streamed logs less useful.
* **Retrain the model on the pinned scikit-learn version.** The saved model was created with scikit-learn 1.1.3 and is loaded with 1.5.1, which produces a version warning.
* **Use a production server configuration.** Turn off Flask debug mode and set an explicit gunicorn start-up command.
* **Add a staging slot.** Deploy to a staging slot first and swap into production after a smoke test.
* **Load test the app.** Add a Locust test to measure how the `/predict` route behaves under load.

## Demo

See https://drive.google.com/drive/folders/1BQR5lir7p0ESYIJTXtYctDBueeiaN0fs?usp=drive_link

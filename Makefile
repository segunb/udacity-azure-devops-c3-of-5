setup:
	# sudo add-apt-repository ppa:deadsnakes/ppa
	# sudo apt install python3 python3-venv
	python3 -m venv --clear ~/.udacity-c-3-of-5
	. ~/.udacity-c-3-of-5/bin/activate && $(MAKE) install
	
install:
	pip install --upgrade pip && pip install -r requirements.txt

test:
	 #python -m pytest -vv test_hello.py

lint:
	pylint --disable=R,C,W1203 app.py

all: install lint test
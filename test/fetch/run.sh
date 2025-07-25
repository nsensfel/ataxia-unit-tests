#!/bin/bash
PREV_DIR=$(pwd)
SCRIPT_DIR=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

cd $SCRIPT_DIR
rm -rf fetch_test_db other_fetch_test_db
rm -rf *.beam
erlc *.erl
erl -pa ~/src/ataxia/ebin -noshell -s ataxia_test run -s init stop

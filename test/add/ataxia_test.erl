-module(ataxia_test).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% DEFINES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% TYPES %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% EXPORTS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
-export([run/0]).

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% LOCAL FUNCTIONS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%

-spec test_0 () -> 'ok' | 'error'.
test_0 () ->
	io:format("[I] Testing add with temporary write lock...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add(S0Client, add_test_db, {temp, write}, <<"Test 0.">>),

	case Result of
		{ok, ID, Version} ->
			io:format
			(
				"[O] Test successful. Item added with ID ~p, Version ~p.~n",
				[ID, Version]
			),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_1 () -> 'ok' | 'error'.
test_1 () ->
	io:format("[I] Testing add with write lock...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add(S0Client, add_test_db, write, <<"Test 1.">>),

	case Result of
		{ok, ID, Lock, Version} ->
			io:format
			(
				"[O] Test successful. Item added with ID ~p, Version ~p, obtained lock ~p.~n",
				[ID, Version, Lock]
			),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_2 () -> 'ok' | 'error'.
test_2 () ->
	io:format("[I] Testing add with temporary read lock...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add(S0Client, add_test_db, {temp, read}, <<"Test 2.">>),

	case Result of
		{error, lock} ->
			io:format("[O] Test successful. Operation failed because of lock.~n"),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_3 () -> 'ok' | 'error'.
test_3 () ->
	io:format("[I] Testing add to non-existent DB...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add(S0Client, not_add_test_db, write, <<"Test 3.">>),

	case Result of
		{error, id} ->
			io:format ( "[O] Test successful. Operation failed because of id.~n"),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%% EXPORTED FUNCTIONS %%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%%
-spec run () -> 'ok'.
run () ->
	ataxia_server:start_node_processes(),
	ataxia_database:ensure_exists([{add_test_db, id}]),

	ok = test_0(),
	ok = test_1(),
	ok = test_2(),
	ok = test_3(),

	io:format("[O] All tests completed.~n"),

	ok.

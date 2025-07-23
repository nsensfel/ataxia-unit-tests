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
	io:format("[I] Testing add_at with temporary write lock...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add_at
		(
			S0Client,
			add_at_test_db,
			<<"t0">>,
			{temp, write},
			<<"Test 0.">>
		),

	case Result of
		{ok, V} ->
			io:format("[O] Test successful. Item added with version ~p.~n", [V]),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_1 () -> 'ok' | 'error'.
test_1 () ->
	io:format("[I] Testing add_at with write lock...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add_at
		(
			S0Client,
			add_at_test_db,
			<<"t1">>,
			write,
			<<"Test 1.">>
		),

	case Result of
		{ok, Lock, Version} ->
			io:format
			(
				"[O] Test successful. Item added with version ~p, obtained lock ~p.~n",
				[Version, Lock]
			),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_2 () -> 'ok' | 'error'.
test_2 () ->
	io:format("[I] Testing add_at with temporary read lock...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add_at
		(
			S0Client,
			add_test_db,
			<<"t2">>,
			{temp, read},
			<<"Test 2.">>
		),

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
	io:format("[I] Testing add_at to non-existent DB...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add_at
		(
			S0Client,
			not_add_at_test_db,
			<<"t3">>,
			write,
			<<"Test 3.">>
		),

	case Result of
		{ok, Lock, Version} ->
			io:format
			(
				"[O] Test successful. Object version ~p, Lock is ~p.~n",
				[Version, Lock]
			),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_4 () -> 'ok' | 'error'.
test_4 () ->
	io:format("[I] Testing add_at to already used ID...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:add_at
		(
			S0Client,
			add_at_test_db,
			<<"t0">>,
			write,
			<<"Test 4.">>
		),

	case Result of
		{error, id} ->
			io:format("[O] Test successful. Operation failed because of id.~n"),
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
	ataxia_database:ensure_exists([{add_at_test_db, free}]),

	ok = test_0(),
	ok = test_1(),
	ok = test_2(),
	ok = test_3(),
	ok = test_4(),

	io:format("[O] All tests completed.~n"),

	ok.

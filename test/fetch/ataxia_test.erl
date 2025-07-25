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

-spec test_0 (ataxia_id:type(), ataxia_id:type()) -> 'ok' | 'error'.
test_0 (AddID0, AddID1) ->
	io:format("[I] Testing fetch with temporary write lock...~n"),

	S0Client = ataxia_client:new(),

	{S1Client, ResultA} =
		ataxia_client:fetch(S0Client, fetch_test_db, AddID0, {temp, write}),

	{_S2Client, ResultB} =
		ataxia_client:fetch(S1Client, fetch_test_db, AddID1, {temp, write}),

	case {ResultA, ResultB} of
		{{ok, _VerA, _ValA}, {ok, _VerB, _ValB}} ->
			io:format
			(
				"[O] Test successful. Found entries: ~p.~n",
				[{ResultA, ResultB}]
			),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_1 (ataxia_id:type(), ataxia_id:type()) -> 'ok' | 'error'.
test_1 (AddID0, AddID1) ->
	io:format("[I] Testing fetch with write lock...~n"),

	S0Client = ataxia_client:new(),

	{S1Client, ResultA} =
		ataxia_client:fetch(S0Client, fetch_test_db, AddID0, write),

	{_S2Client, ResultB} =
		ataxia_client:fetch(S1Client, fetch_test_db, AddID1, write),

	case {ResultA, ResultB} of
		{{ok, LockA, _VerA, _ValA}, {ok, LockB, _VerB, _ValB}} ->
			io:format
			(
				"[O] Test successful. Found entries: ~p.~n",
				[{ResultA, ResultB}]
			),
			ataxia_client:release_lock(LockA),
			ataxia_client:release_lock(LockB),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_2 (ataxia_id:type()) -> 'ok' | 'error'.
test_2 (AddAtID) ->
	io:format("[I] Testing fetch to add_at DB (temp read lock)...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:fetch(S0Client, other_fetch_test_db, AddAtID, {temp, read}),

	case Result of
		{ok, _VerA, _ValA} ->
			io:format("[O] Test successful: ~p.~n", [Result]),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_3 () -> 'ok' | 'error'.
test_3 () ->
	io:format("[I] Testing fetch from non-existent DB...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:fetch
		(
			S0Client,
			not_other_fetch_test_db,
			ataxia_id:table_manager(),
			{temp, read}
		),

	case Result of
		{error, id} ->
			io:format("[O] Test successful: unknown ID.~n"),
			ok;

		Other ->
			io:format("[E] Unexpected result: ~p.~n", [Other]),
			error
	end.

-spec test_4 () -> 'ok' | 'error'.
test_4 () ->
	io:format("[I] Testing fetch from non-existent ID...~n"),

	S0Client = ataxia_client:new(),

	{_S1Client, Result} =
		ataxia_client:fetch
		(
			S0Client,
			other_fetch_test_db,
			<<"wrong_id">>,
			{temp, read}
		),

	case Result of
		{error, id} ->
			io:format("[O] Test successful: unknown ID.~n"),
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
	ataxia_database:ensure_exists
	(
		[
			{fetch_test_db, id},
			{other_fetch_test_db, free}
		]
	),
	S0Client = ataxia_client:new(),
	{S1Client, {ok, Entry0ID, _Entry0Version}} =
		ataxia_client:add(S0Client, fetch_test_db, {temp, write}, <<"T0 Value">>),

	{S2Client, {ok, Entry1ID, _Entry1Version}} =
		ataxia_client:add(S1Client, fetch_test_db, {temp, write}, <<"T1 Value">>),

	{_S3Client, {ok, _Entry2Version}} =
		ataxia_client:add_at
		(
			S2Client,
			other_fetch_test_db,
			<<"another_id">>,
			{temp, write},
			<<"T2 Value">>
		),

	ok = test_0(Entry0ID, Entry1ID),
	ok = test_1(Entry0ID, Entry1ID),
	ok = test_2(<<"another_id">>),
	ok = test_3(),
	ok = test_4(),

	io:format("[O] All tests completed.~n"),

	ok.

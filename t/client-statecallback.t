use strict;
use warnings;
use OPCUA::Open62541 qw(STATUSCODE_GOOD STATUSCODE_BADCONNECTIONCLOSED
    :SECURECHANNELSTATE :SESSIONSTATE);

use OPCUA::Open62541::Test::Server;
use OPCUA::Open62541::Test::Client;
use Test::More tests =>
    OPCUA::Open62541::Test::Server::planning() +
    OPCUA::Open62541::Test::Client::planning() + 15;
use Test::Exception;
use Test::LeakTrace;
use Test::NoWarnings;
use Test::Warn;

ok(my $client = OPCUA::Open62541::Client->new(), "client");
ok(my $config = $client->getConfig(), "config");
lives_ok { $config->setStateCallback(sub {}) }
    "state callback";
no_leaks_ok { $config->setStateCallback(sub {}) }
    "state callback leak";
lives_ok { $config->setStateCallback(undef) }
    "state callback undef";
no_leaks_ok { $config->setStateCallback(undef) }
    "state callback undef leak";
no_leaks_ok {
    $config->setStateCallback(sub {});
    $config->setStateCallback(undef);
} "state callback set unset";
throws_ok { $config->setStateCallback("foo") }
    qr/Callback 'foo' is not a CODE reference /, "state callback code";
no_leaks_ok { eval { $config->setStateCallback("foo") } }
    "state callback code leak";
throws_ok { $config->setStateCallback([]) }
    qr/Callback 'ARRAY.*' is not a CODE reference /, "state callback array";
no_leaks_ok { eval { $config->setStateCallback([]) } }
    "state callback array leak";
undef $config;

my $server = OPCUA::Open62541::Test::Server->new();
$server->start();
$client = OPCUA::Open62541::Test::Client->new(port => $server->port());
$client->start();
$server->run();

my $buildinfo = $server->{config}->getBuildInfo();
my $v13 = $buildinfo->{BuildInfo_softwareVersion} =~ /^1\.[0-3]\./;

my @states;
my $callback = sub {
    my ($c, $channel, $session, $connect) = @_;
    # numeric compare to avoid an additional test per callback
    push @states, [ $c == $client->{client} ? "client" : "$c",
	$channel, $session, $connect ];
};
lives_ok { $client->{config}->setStateCallback($callback); }
    "set state callback";

my @expect;
if ($v13) {
    @expect = (
	[ SECURECHANNELSTATE_HEL_SENT,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_ACK_RECEIVED,	SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_OPN_SENT,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_OPEN,		SESSIONSTATE_CLOSED ],
    );
    # client closes and reopens with discovery and endpoint url
    push @expect, (
	[ SECURECHANNELSTATE_CLOSED,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_FRESH,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_HEL_SENT,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_ACK_RECEIVED,	SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_OPN_SENT,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_OPEN,		SESSIONSTATE_CLOSED ],
    ) if OPCUA::Open62541::ClientConfig->can('setApplicationUri');
} else {
    @expect = (
	[ SECURECHANNELSTATE_CONNECTING,	SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_HEL_SENT,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_OPN_SENT,		SESSIONSTATE_CLOSED ],
	[ SECURECHANNELSTATE_OPEN,		SESSIONSTATE_CLOSED ],
    );
}
push @expect, (
    [ SECURECHANNELSTATE_OPEN,		SESSIONSTATE_CREATE_REQUESTED ],
    [ SECURECHANNELSTATE_OPEN,		SESSIONSTATE_CREATED ],
    [ SECURECHANNELSTATE_OPEN,		SESSIONSTATE_ACTIVATE_REQUESTED ],
    [ SECURECHANNELSTATE_OPEN,		SESSIONSTATE_ACTIVATED ],
);
$_ = [ "client", @$_, STATUSCODE_GOOD ] foreach @expect;
$client->run();
is_deeply(\@states, \@expect, "states connected");

@states = ();
if ($v13) {
    @expect = (
	[ SECURECHANNELSTATE_OPEN,	SESSIONSTATE_CLOSING,
	    STATUSCODE_GOOD ],
	[ SECURECHANNELSTATE_CLOSED,	SESSIONSTATE_CLOSED,
	    STATUSCODE_GOOD ],
    );
} else {
    # newer open62541 reports closed connection after disconnect
    @expect = (
	[ SECURECHANNELSTATE_CLOSED,	SESSIONSTATE_CLOSED,
	    STATUSCODE_BADCONNECTIONCLOSED ],
    );
}
$_ = [ "client", @$_ ] foreach @expect;
$client->stop();
is_deeply(\@states, \@expect, "states disconnected");

$server->stop();

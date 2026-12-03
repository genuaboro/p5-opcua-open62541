use strict;
use warnings;

use 5.026001;
use ExtUtils::MakeMaker;

use Devel::CheckLib;

# Set OPEN62541_PREFIX to use an open62541 that is not installed in /usr/local.
my $prefix = $ENV{OPEN62541_PREFIX} || '/usr/local';
my $libpath = "$prefix/lib";
my $incpath = "$prefix/include";

check_lib_or_exit(
    lib			=> 'open62541',
    header		=> 'open62541/types.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
);

my @have;
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	(void)serverConfig.customHostname;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/server.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ServerConfig_customHostname');
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	(void)serverConfig.serverUrls;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/server.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ServerConfig_serverUrls');
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	(void)serverConfig.secureChannelPKI;
	(void)serverConfig.sessionPKI;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/server.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ServerConfig_PKI');
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	UA_CertificateVerification verifyX509;
	(void)UA_AccessControl_default(&serverConfig,
	    0, &verifyX509, NULL, 0, NULL);",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/plugin/accesscontrol_default.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_AccessControl_default_verifyX509');
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	(void)UA_AccessControl_defaultWithLoginCallback(&serverConfig,
	    0, NULL, NULL, 0, NULL, NULL, NULL);",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/plugin/accesscontrol_default.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_AccessControl_defaultWithLoginCallback');
check_lib(
    function		=> 'crypt_checkpass("", "");',
    lib			=> 'c',
    header		=> [qw(pwd.h unistd.h)],
) and push @have, uc('crypt_checkpass');
check_lib(
    function		=> "
	(void)UA_Client_sendAsyncBrowseNextRequest(NULL, NULL, NULL,
	    NULL, NULL);",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/client_highlevel_async.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_Client_sendAsyncBrowseNextRequest');
check_lib(
    function		=> "
	UA_ClientConfig clientConfig;
	(void)clientConfig.applicationUri;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/client.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ClientConfig_applicationUri');
check_lib(
    function		=> "
	UA_SessionlessInvokeRequestType requestType;
	(void)requestType.urisVersionSize;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/client.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_SessionlessInvokeRequestType_urisVersionSize');
check_lib(
    function		=> "
	UA_ProgramDiagnostic2DataType dataType;
	UA_StatusResult statusResult;
	statusResult = dataType.lastMethodReturnStatus;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/client.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ProgramDiagnostic2DataType_StatusResult');
check_lib(
    function		=> "
	UA_SubscriptionDiagnosticsDataType dataType;
	(void)dataType.eventQueueOverflowCount;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/types.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_SubscriptionDiagnosticsDataType_eventQueueOverflowCount');
check_lib(
    function		=> "
	UA_CertificateGroup certificateGroup;
	(void)certificateGroup;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/plugin/certificategroup.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_CertificateGroup');
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	UA_GlobalNodeLifecycle *nodeLifecycle;
	nodeLifecycle = serverConfig.nodeLifecycle;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/server.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ServerConfig_nodeLifecycle_pointer');
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	UA_ClientConfig clientConfig;
	UA_Logger *logging;
	logging = serverConfig.logging;
	logging = clientConfig.logging;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> [qw(open62541/server.h open62541/client.h)],
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_Config_logging');
check_lib(
    function		=> "
	UA_ClientAsyncCreateSubscriptionCallback subscriptionCallback;
	UA_ClientAsyncCreateMonitoredItemsCallback monitoredItemsCallback;
	(void)subscriptionCallback;
	(void)monitoredItemsCallback;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/client_subscriptions.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ClientAsyncCreateSubscriptionCallback');
check_lib(
    function		=> "
	UA_ServerConfig serverConfig;
	(void)serverConfig.allowNonePolicyPassword;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/server.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ServerConfig_allowNonePolicyPassword');
check_lib(
    function		=> "
	UA_ClientConfig clientConfig;
	(void)clientConfig.allowNonePolicyPassword;",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> 'open62541/client.h',
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_ClientConfig_allowNonePolicyPassword');
check_lib(
    function		=> "
	UA_String string;
	va_list args;
	(void)UA_String_vformat(&string, \"\", args);",
    not_execute		=> 1,
    lib			=> 'open62541',
    header		=> [qw(stdarg.h open62541/types.h)],
    libpath		=> $libpath,
    incpath		=> $incpath,
) and push @have, uc('UA_String_vformat');
# Enum values have changed between open62541 versions, enum names are
# not visible to the preprocessor.  Check which ones exist.
open(my $cfh, '<', 'lib/OPCUA/Open62541/Constant.pm')
    or die "Open 'lib/OPCUA/Open62541/Constant.pm' for reading failed: $!";
while (<$cfh>) {
    my ($prefix, $str) = /^(SECURECHANNELSTATE) (\w+)$/
	or next;
    check_lib(
	function	=> "(void)UA_${prefix}_${str};",
	not_execute	=> 1,
	lib		=> 'open62541',
	header		=> 'open62541/client.h',
	libpath		=> $libpath,
	incpath		=> $incpath,
    ) and push @have, uc("UA_${prefix}_${str}");
}
close($cfh);
my @defines = map { "-DHAVE_$_=1" } @have;

WriteMakefile(
    NAME		=> 'OPCUA::Open62541',
    VERSION_FROM	=> 'lib/OPCUA/Open62541.pm',
    CONFIGURE_REQUIRES	=> {
	'Devel::CheckLib'	=> 0,
    },
    EXE_FILES		=> [ 'script/opcua-dump' ],
    PREREQ_PM		=> {},
    ABSTRACT_FROM	=> 'lib/OPCUA/Open62541.pm',
    AUTHOR		=> [
	'Alexander Bluhm <bluhm@genua.de>',
	'Anton Borowka',
	'Arne Becker',
	'Marvin Knoblauch <mknob@genua.de>',
    ],
    LICENSE		=> 'perl_5',
    LIBS		=> ["-L$libpath -lopen62541"],
    DEFINE		=> '',
    INC			=>
	"-I. -I$incpath ".
	"@defines ".
	'-Wall -Wpointer-arith -Wuninitialized -Wstrict-prototypes '.
	'-Wmissing-prototypes -Wunused -Wsign-compare -Wshadow '.
	'-Wno-pointer-sign',
    META_MERGE		=> {
	'meta-spec' => { version => 2 },
	resources => {
	    repository => {
		type => 'git',
		url  => 'git://github.com/bluhm/p5-opcua-open62541.git',
		web  => 'https://github.com/bluhm/p5-opcua-open62541/',
	    },
	},
    },
    #OPTIMIZE		=> '-g -O0 -DDEBUG',
    SIGN		=> 1,
    TEST_REQUIRES	=> {
	'IO::Socket::SSL::Utils'	=> 0,
	'MIME::Base64'			=> 0,
	'Net::SSLeay'			=> 0,
	'Socket6'			=> 0,
	'Test::Deep'			=> 0,
	'Test::EOL'			=> 0,
	'Test::Exception'		=> 0,
	'Test::LeakTrace'		=> 0,
	'Test::NoWarnings'		=> 0,
	'Test::Perl::Critic'		=> 0,
	'Test::Pod'			=> '1.00',
	'Test::Requires'		=> 0,
	'Test::Strict'			=> 0,
	'Test::TCP'			=> 0,
	'Test::Warn'			=> 0,
	'YAML::Tiny'			=> 0,
    },
    clean		=> {
	FILES => [ "*.log", "*.utf8", "*.yaml", "assertlibFPDc52aN.c" ],
    },
);

// ============================================================================
// Reactive Challenge — MongoDB Bootstrap Script
// Executed once on initial container startup via /docker-entrypoint-initdb.d/
//
// Creates the isolated `db_report` database and the least-privilege service
// user `svc_report` for `ms-challenge-report`.
// ============================================================================

const reportDbName = process.env.REPORT_DB_NAME || 'db_report';
const reportUser = process.env.REPORT_DB_USER || 'svc_report';
const reportPassword = process.env.REPORT_DB_PASSWORD || 'lwcH54J8xlr41u6v7fjnvnJTLPvR8f54e5CfQcK8Ua10eHK9j1';

const reportDb = db.getSiblingDB(reportDbName);

const existingUser = reportDb.getUser(reportUser);
if (!existingUser) {
  reportDb.createUser({
    user: reportUser,
    pwd: reportPassword,
    roles: [
      { role: 'readWrite', db: reportDbName },
      // dbAdmin on db_report allows dev-mode index/schema creation on db_report ONLY
      // without granting access to any other database or cluster-level admin privileges.
      { role: 'dbAdmin', db: reportDbName }
    ]
  });
  print(`[init] Created MongoDB user '${reportUser}' for database '${reportDbName}'`);
} else {
  print(`[init] MongoDB user '${reportUser}' already exists in '${reportDbName}'`);
}

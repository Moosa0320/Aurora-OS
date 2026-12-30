.pragma library

var cases = [
    {
        name: "Close in time",
        events: [
            {id:"E1", time:"09:14:02", source:"auth", detail:"Failed login for student-a"},
            {id:"E2", time:"09:14:09", source:"auth", detail:"Failed login for student-a"},
            {id:"E3", time:"09:14:18", source:"auth", detail:"Successful login for student-a, session S24"},
            {id:"E4", time:"09:14:20", source:"process", detail:"note-indexer started, PID 412. Session and parent were not recorded."}
        ],
        linked: false
    },
    {
        name: "Matching session",
        events: [
            {id:"E1", time:"10:02:01", source:"auth", detail:"Failed login for student-b"},
            {id:"E2", time:"10:02:04", source:"auth", detail:"Failed login for student-b"},
            {id:"E3", time:"10:02:12", source:"auth", detail:"Successful login for student-b, session S31"},
            {id:"E4", time:"10:02:15", source:"process", detail:"note-indexer started, PID 520, with session S31."}
        ],
        linked: true
    }
]

function answer(caseIndex, topic) {
    var incident = cases[caseIndex]
    if (topic === "logins")
        return {text:"Two failures were followed by a successful login for the same account. These entries do not establish who made the attempts.", refs:[0,1,2]}
    if (topic === "link")
        return incident.linked
            ? {text:"Both records name session S31, so the process is linked to that login session. The case does not show who physically started it.", refs:[2,3]}
            : {text:"The launch followed the login by two seconds. E4 has no session or parent, so the link to S24 is unconfirmed.", refs:[2,3]}
    if (topic === "limits")
        return incident.linked
            ? {text:"The session identifiers match. A session match alone does not establish personal identity or intent.", refs:[2,3]}
            : {text:"A shared session identifier or a process ancestry record would help connect the launch to the login. E4 contains neither.", refs:[2,3]}
    return {text:"This case can answer questions about login attempts, the process link, and missing evidence.", refs:[]}
}

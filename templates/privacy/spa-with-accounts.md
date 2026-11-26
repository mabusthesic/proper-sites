# Privacy outline: an app or game with accounts

Template from the proper-sites guide. Licence: CC BY 4.0. Read [README.md](README.md) first.

This page sits next to the sign-up form and in the footer. It is the longest of the four because the app keeps data about people.

## 1. Who runs it

> [App name] is made and run by [full name]. Contact: [contact address]. Use it even if you cannot log in.

## 2. Your account

*Rows 14, 15 and 19. List every stored field. Check that the sign-up form's words match.*

> When you sign up we store your username, your email address and a hash of your password made with [bcrypt]. We never see your password. [Your email is used to log in. We never send you email.]

> We also store what you make in the app: [list the kinds, for example saved items, settings, messages you send].

## 3. IP addresses

*Row 16. State the period the code enforces, not the period you intend.*

> [When you sign up and each time you log in, we store the IP address you used. We use it to spot abuse. We keep it for [N days | as long as your account exists].]

## 4. Chat and messages

*Row 17. Every channel, where it is stored, and every relay.*

> [Channel] messages are [kept in memory only and lost when the server restarts | stored until [when]]. [Private messages are stored until one of the accounts is deleted.]

*If any channel is relayed to an outside service, this paragraph is required, and the same fact appears on the screen where people chat:*

> Messages in [channel] are also posted to [service], with your username. [Messages from [service] appear in the app with the sender's [service] name.] [Service]'s own privacy policy covers what it keeps.

## 5. Cookies and browser storage

*Rows 10 and 11.*

> When you log in, the server sets one cookie, `[name]`, that keeps you logged in for [N days]. The app needs it. It is not used for anything else.

> The app also keeps these in your browser: [list each key and what it holds, for example your login token, recent messages including other people's words, display settings]. [Logging out [clears | does not clear] them.]

## 6. Other services

*Rows 12 and 13. Only services switched on in production. Check the live configuration, not the code's defaults.*

> [Service] receives [what] when [when], because [why].

## 7. Analytics

> [As in the showcase outline, section 3.]

## 8. Deleting your account

*Row 18. Describe what the code does today. Test it on a copy first.*

> Settings, then Delete Account, removes [what]. It does not remove [what stays: copies already sent to [service], messages other people's browsers keep, backup copies until [N days]]. If you cannot log in, email [contact address] from the address on the account.

## 9. Children

*Row 20. Only if the app asks for no age.*

> [App name] is not directed to children under 13. If we learn an account belongs to a child under 13, we delete it.

## 10. Backups

*Row 4.*

> The database is backed up [nightly]. Backup copies are kept for [N days], so deleted data leaves the backups within [N days].

## 11. If something goes wrong

> If a breach exposes your data, we will tell you by [how] and say what was exposed.

*Only if a breach plan exists.*

## 12. Your choices, Do Not Track, changes

> [As in the showcase outline, sections 9 to 11.]

> Effective [date].

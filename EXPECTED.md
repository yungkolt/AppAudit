# Expected findings

| # | App setup | Credentials | Owners | Permissions | Combined |
| --- | --- | --- | --- | --- | --- |
| 1 | Active owner, secret valid for a year | no | no | no | no |
| 2 | Active owner, expired secret | yes | no | no | no |
| 3 | Active owner, secret expires in 10 days | yes | no | no | no |
| 4 | Active owner, one expired secret and one valid for a year | yes | no | no | no |
| 5 | Active owner, no secret, Mail.Read requested but not granted | no | no | no | no |
| 6 | No owner, secret valid for a year | no | yes | no | no |
| 7 | Only owner is disabled, secret valid for a year | no | yes | no | no |
| 8 | One active and one disabled owner, secret valid for a year | no | no | no | no |
| 9 | Active owner, secret valid for a year, Mail.Read granted | no | no | yes | no |
| 10 | No owner, expired secret, Mail.Read granted | yes | yes | yes | yes |

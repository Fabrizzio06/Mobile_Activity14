# Mobile_Activity14

## Part 1 · Create the SwiftUI app

Create a SwiftUI app with:

- A simple login screen (email and password) with a single user role.
- A CRUD of anything you want (for example tasks, products, events or books): list, create, update and delete.
- MVVM: all logic lives in the ViewModel. The data operations live in a service; views contain no data or networking code.
- Error handling: when something goes wrong, show the user a descriptive message that explains what happened (for example, "The title is required" instead of "Error").

> Tip: in this part you can start with your data in memory. If your ViewModel uses a service, in Part 2 you only change the service to call your API.

## Part 2 · Connect it to your API on the VM

Connect your app to the API you built in Security Activity 10, running dockerized on your VM:

- Database and endpoints: create the table for your resource in postgres-db and add the CRUD endpoints to your API:
  - `GET /<resource>`
  - `POST /<resource>`
  - `PUT /<resource>/:id`
  - `DELETE /<resource>/:id`
- JWT: your login calls `POST /login`, keeps the token (not in UserDefaults) and sends it on every request with the header `Authorization: Bearer <token>`. All CRUD endpoints are protected with the `verificarToken` middleware from Activity 10.
- SQL injection prevention: every query that uses data sent by the user must be protected. Use one of these techniques:
  - Parameterized queries: use placeholders and an array of values, as the secure app.js from Activity 10 does:
    `pool.query('DELETE FROM tasks WHERE id = $1', [id])`
  - ORM (for example Sequelize or Prisma): use its methods instead of writing SQL:
    `Task.destroy({ where: { id } })`
  - ⚠️ An ORM does not protect you if you write raw SQL with interpolation, as in `sequelize.query(...${id})` or Prisma's `$queryRawUnsafe`.

  ❌ Never build SQL by concatenating strings with user data.
- HTTPS: the app calls your API over HTTPS through Nginx.
- Error handling: if a request to the API fails, show the user a descriptive message that explains what happened (for example, "Your session expired, please log in again" or "Check your connection").

⚠️ To test from the simulator, install your local CA:

```
xcrun simctl keychain booted add-root-cert ~/certs/ca.crt
```

Never copy ca.key or server.key into your project.

⚠️ Your VM is only reachable from the campus network or the VPN.

This is part of the activity Security Activity 11, add certificate pinning to your app.

⚠️ Important: this activity is the base of your individual interview. You will explain your code and modify it live. Code you cannot explain will not be credited.

## Clean Code

- Descriptive names for variables and functions.
- Short functions with one responsibility.
- Consistent indentation and formatting.
- No duplicated code (DRY).
- Error handling: no `try!` and no ignored errors.

## Submissions

- GitHub repository or a .zip with the app project folder (a folder named the same as the project, containing another folder with the same name and the .xcodeproj file).
- GitHub repository or a .zip of your API (app.js, Dockerfile and .env.example). Do not include .env or any .key file.
- A video (max. 5 minutes) showing:
  - `docker ps` on your VM with your containers running.
  - Login and the four CRUD operations working in the app, connected to your API.
  - At least one error message shown to the user.
  - A walk through your ViewModel, your service and one of your new API endpoints.
- Delivery method: Canvas, using the Submit Assignment button at the top of this screen.

## Evaluation

- (20%) CRUD operations: the app performs Create, Read, Update and Delete, and the list updates after each operation, following MVVM and clean code principles.
- (20%) JWT authentication: the login gets the token from POST /login, the app sends it on every request (Authorization: Bearer <token>) without storing it in UserDefaults, and the API endpoints are protected with verificarToken.
- (20%) API deployed on the VM: the CRUD endpoints run dockerized on your VM and prevent SQL injection with parameterized queries or an ORM.
- (20%) Error handling: errors are handled and the user always sees a descriptive message that explains what happened.
- (20%) HTTPS with the server certificate: the app connects to your API over HTTPS through Nginx, validating the certificate signed by your local CA.
- Bonus (+10%): certificate pinning integrated and working.

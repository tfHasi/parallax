# Parallax Merchant Orders

A Flutter take-home app for merchants to track the shipping progress of customer orders.
It uses a Postman mock API and follows the supplied Figma screens.

## Covered

- Login with input validation and error messages
- Dashboard with order, finance, and status statistics
- Orders grouped by status, with filtered lists
- Order details overlay with merchant and customer details, history, invoices, and remarks
- Add and view remarks
- Download orders as Excel; saved locally and uploaded to Firestore when the file is 700 KB or smaller
- Forgot-password dialog
- Focused unit, BLoC, and widget tests

## Not Covered

- Order location tracking on a map
- Push notifications when order status changes

These were left out while prioritising the core flows and Figma UI. Location tracking could use Google Maps with a route polyline; notifications could use FCM triggered by order status updates.

## Setup

- Flutter 3.50.3 stable; Dart 3.14.3 or newer
- Clone the repository and install dependencies:

  ```sh
  git clone https://github.com/tfHasi/parallax.git
  cd parallax
  flutter pub get
  ```

- Confirm the mock server base URL in `lib/core/constants.dart`.
- Firebase options and Android configuration are included in the repository.
- Connect an Android device, then run:

  ```sh
  flutter run
  ```

## Mock Server

Base URL: `https://1102d0f6-a128-43d8-9d4b-65f854f7f9f8.mock.pstmn.io`

| Method | Path | Purpose |
| --- | --- | --- |
| POST | `/login` | Authenticate a merchant |
| GET | `/dashboard` | Load dashboard statistics |
| GET | `/orders/summary` | Load order counts by status |
| GET | `/orders` | Load orders |
| POST | `/orders/{id}/remarks` | Add an order remark |
| GET | `/status-statistics` | Load status statistics |
| POST | `/forgot-password` | Request password-reset instructions |

Test credentials: `merchant@test.com` / `password123`

The mock server returns fixed data. Added remarks are shown in the current session but are not persisted after restart.

## Architecture and Approach

- Feature-based folders separate `data`, `bloc`, and `presentation`.
- `flutter_bloc` manages UI state; repositories use `dio` for API requests.
- Firebase is initialized for the app; Firestore stores eligible Excel exports.
- Shared widgets and styling support the Figma-based screens.

## Challenges and Limitations

- Mock responses are fixed, so order and remark changes are not persisted by the server.
- Excel files larger than 700 KB are saved locally but not uploaded to Firestore.
- Login, forgot password, and order data use mock endpoints rather than a production backend.

## Possible Improvements

- Add Google Maps order tracking with a route polyline.
- Send FCM notifications from an order-status update trigger.
- Replace mock endpoints with a persistent backend for orders and remarks.

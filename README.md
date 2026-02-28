# Testing the Landmarks App

Testing the iOS app with closure-based dependency injection, stateful mocks, and no server required.

This is the companion project for the blog post: [Testing the Landmarks App with Dependency Injection](https://kylebrowning.com/posts/testing-landmarks-app)

## Overview

This project demonstrates:

- Reservation feature built with the same closure-based DI pattern
- `ReservationStore` with observable state and computed filtered views
- `MockReservationStore` for stateful mocking across operations
- `ReservationService` with live, mock, preview, and unimplemented variants
- API model to domain model mapping with validation
- Unit tests for stores, services, and mapping layers
- Integration tests with custom service closures and call logging
- `.unimplemented` pattern to catch unexpected service calls

## License

MIT

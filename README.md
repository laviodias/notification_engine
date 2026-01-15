# Notification Engine

A distributed notification processing system built with Ruby on Rails and Apache Kafka. This application implements an event-driven architecture using event sourcing patterns to handle notification requests, process them asynchronously, and maintain a complete audit trail of all notification events.

## Overview

The Notification Engine is designed to receive notification requests, process them through Kafka message queues, and maintain an immutable event log of all notification-related activities. The system follows event sourcing principles, storing all state changes as a sequence of events, enabling full traceability and audit capabilities.

## Architecture

The system is built on the following core components:

- **Rails 8.1.1**: Web framework providing RESTful API endpoints
- **Apache Kafka**: Message broker for asynchronous event processing
- **Karafka**: Ruby framework for building Kafka consumers and producers
- **PostgreSQL**: Primary database for event storage and application data
- **Redis**: Caching layer and job queue backend

## Key Features

### Event Sourcing

All notification state changes are persisted as events in the `notification_events` table. Each event contains:
- `aggregate_id`: Unique identifier for the notification
- `event_type`: Type of event (e.g., "NotificationProcessed", "NotificationFinished")
- `data`: JSON payload containing event-specific information
- `metadata`: Additional contextual information
- `sequence_number`: Ordering mechanism for event replay

### Kafka Topics

The system processes messages through two primary Kafka topics:

1. **notification_requested**: Receives incoming notification requests from external systems
2. **notification_events**: Stores processed notification events for downstream consumption

Both topics are configured with dead letter queues (`notification_requested_errors` and `notification_events_errors`) that capture messages after three failed processing attempts.

### Error Handling

Failed message processing is handled through dead letter queues. Messages that fail processing after the configured retry limit (3 attempts) are automatically routed to error topics, preventing message loss and enabling manual investigation.

## Prerequisites

- Docker and Docker Compose
- Ruby 3.3.5 (if running without Docker)
- PostgreSQL 15
- Apache Kafka 3.7.0
- Redis 7

## Local Development Setup

### Using Docker Compose

The recommended approach for local development is using Docker Compose, which orchestrates all required services:

1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd notification_engine
   ```

2. **Build and start all services**:
   ```bash
   docker compose up --build
   ```

   This command will:
   - Build the Rails application container
   - Start PostgreSQL, Redis, and Kafka services
   - Start the Rails web server on port 3000
   - Start the Karafka worker process for message consumption

3. **Initialize the database**:
   ```bash
   docker compose exec web bundle exec rails db:create db:migrate
   ```

4. **Set up Karafka Web UI** (optional):
   ```bash
   docker compose exec web bundle exec karafka-web install
   ```

### Environment Variables

The following environment variables are configured in `docker-compose.yml`:

- `DATABASE_URL`: PostgreSQL connection string
- `REDIS_URL`: Redis connection string
- `KAFKA_BROKERS`: Kafka broker addresses (default: `kafka:9092`)
- `RAILS_ENV`: Application environment (development/production)

### Service Endpoints

Once the services are running:

- **Rails API**: http://localhost:3000
- **Karafka Web UI**: http://localhost:3000/karafka
- **PostgreSQL**: localhost:5432
- **Redis**: localhost:6379
- **Kafka**: localhost:9092

## API Endpoints

### Create Notification

```http
POST /notifications
Content-Type: application/json

{
  "id": "uuid",
  "email": "user@example.com",
  "subject": "Notification Subject",
  "body": "Notification body content"
}
```

### List Notifications

```http
GET /notifications
```

### Health Check

```http
GET /up
```

## Project Structure

```
notification_engine/
├── app/
│   ├── consumers/          # Karafka message consumers
│   │   ├── application_consumer.rb
│   │   ├── notification_requested_consumer.rb
│   │   └── notification_events_consumer.rb
│   ├── controllers/        # Rails API controllers
│   ├── models/             # ActiveRecord models
│   │   └── notification_event.rb
│   └── serializers/        # JSON serializers
├── config/
│   ├── routes.rb           # API route definitions
│   └── database.yml        # Database configuration
├── db/
│   └── migrate/            # Database migrations
├── karafka.rb              # Karafka application configuration
├── docker-compose.yml       # Docker services orchestration
└── Dockerfile.dev          # Development container definition
```

## Message Flow

1. External system sends notification request to Rails API endpoint
2. API endpoint publishes message to `notification_requested` Kafka topic
3. `NotificationRequestedConsumer` processes the message:
   - Creates a `NotificationEvent` record with event type "NotificationProcessed"
   - Publishes event to `notification_events` topic
4. `NotificationEventsConsumer` processes the event:
   - Creates a `NotificationEvent` record with event type "NotificationFinished"
   - Completes the notification processing workflow

## Development

### Running Tests

```bash
docker compose exec web bundle exec rspec
```

### Database Migrations

```bash
docker compose exec web bundle exec rails db:migrate
```

### Rails Console

```bash
docker compose exec web bundle exec rails console
```

### Karafka Console

```bash
docker compose exec karafka_worker bundle exec karafka console
```

## Monitoring

The Karafka Web UI provides real-time monitoring of:
- Message consumption rates
- Consumer lag
- Topic partition status
- Error rates and dead letter queue metrics

Access the monitoring interface at http://localhost:3000/karafka after running the installation command.

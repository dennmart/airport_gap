# Repository Guidelines

## Project Structure

Airport Gap is a Rails application for looking up airports, calculating distances, and managing favorites. Routes live in `config/routes.rb`. Keep HTTP handling in `app/controllers/`, persistence and validations in `app/models/`, and API response formatting in `app/serializers/`. Put reusable operations such as `AirportDistance` in `app/services/`.

Use `app/views/` for HTML templates, `app/javascript/` for JavaScript sources, and `app/assets/` for styles and other assets. Edit JavaScript sources directly. esbuild generates the bundles in `app/assets/builds/`.

## Local Development and Builds

Use the Ruby and Node.js versions pinned in `.tool-versions`. Install Bundler, Yarn, PostgreSQL, and Foreman.

- Run `yarn install` to install JavaScript dependencies.
- Run `bin/setup --skip-server` to install gems and prepare the database.
- Run `bin/dev` to start Rails at http://localhost:3000 and watch JavaScript and Tailwind CSS for changes.
- Run `yarn build` and `bin/rails tailwindcss:build` for one-time asset builds.

### Runtime Version Management

- Treat `.tool-versions` as the source of truth for exact Ruby and Node.js versions.
- Keep GitHub Actions and Docker builds configured to read versions from `.tool-versions`. Avoid hardcoding runtime versions.
- `Gemfile` reads the Ruby version from `.tool-versions`. Do not hardcode it there.
- Use a compatible Node.js version range in `package.json` under `engines.node`. Review it when upgrading Node.js.
- Use `bin/docker-build -t airportgap:latest` to build the Docker image locally.
- Run `bin/docker-build --check` to validate Dockerfile changes.

## Coding Style

Indent Ruby with two spaces. Use `snake_case` for methods and filenames and `CamelCase` for classes. For example, define `AirportDistance` in `airport_distance.rb`. Use explicit hash values such as `airport: airport`. Run `bin/rubocop` to check the rules in `.rubocop.yml`.

## Testing

Use RSpec and name files `*_spec.rb`. Mirror application directories under `spec/` and keep Factory Bot definitions in `spec/factories/`. For API changes, cover successful responses and relevant errors in `spec/requests/api/`. Check both HTTP status and response content.

Run `bin/rspec spec/requests/api/airports_spec.rb` for a focused check or `bin/rails spec` for the full suite. No minimum coverage percentage is configured. Run `bin/ci` before opening a pull request to check setup, style, security, and tests.

## Commits and Pull Requests

Follow the short, imperative commit subjects used in Git history, such as “Update outdated dependencies”. Keep each commit focused on one change.

Describe the change and its purpose, link related issues, and list the checks you ran. Include sample responses for API changes or screenshots for visible UI changes.

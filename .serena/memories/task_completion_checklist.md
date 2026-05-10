# Task Completion Checklist

When a coding task is completed, ensure the following:

1. **Linting:** Run `bundle exec rubocop` and fix any offenses
2. **Security:** Run `bundle exec brakeman` if changes touch controllers, views, or routes
3. **Tests:** Run `bin/rails test` to ensure all tests pass
4. **Migrations:** If schema changed, verify `bin/rails db:migrate` runs cleanly
5. **Tailwind:** If CSS classes changed, verify `bin/rails tailwindcss:build` succeeds
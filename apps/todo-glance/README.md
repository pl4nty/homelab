# todo-glance

A [Smartspacer](https://github.com/KieronQuinn/Smartspacer) plugin that shows Todoist tasks in Android's At a Glance, on the lock screen and home screen. Tasks don't need a time.

The card shows the first task, its deadline and how many more there are. Tapping it opens Todoist.

## Setup

1. Install Smartspacer and turn on Native Smartspace, which needs [Shizuku](https://github.com/thedjchi/Shizuku).
2. Install the plugin, then add the Todo Glance target in Smartspacer.
3. Enter a Todoist API token and a Todoist filter. The default is `today | overdue`.

## Limits

- Tasks refresh every 15 minutes, the shortest period Android allows.
- Native Smartspace stops when the phone restarts, until Shizuku runs again.
- Deadlines need a paid Todoist plan.
- CI builds the APK unsigned, so it can't be installed until it's signed.

The debug build reads tasks from `http://localhost:8080`, for tests with a fake server.

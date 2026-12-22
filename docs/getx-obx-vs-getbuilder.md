# GetX: Obx vs GetBuilder

Notes from using GetX for state management in production Flutter apps.

## The short version

- **Obx** listens to reactive (`.obs`) values. When a value it reads changes,
  only the widget inside `Obx` rebuilds — automatically, no manual call needed.
- **GetBuilder** rebuilds when the controller calls `update()`. It does not
  listen to `.obs` values by itself; you decide exactly when the UI refreshes.

Neither one navigates or transfers data between screens — that is
`Get.to()` / `Get.arguments`. Obx and GetBuilder only control rebuilding.

## Example

```dart
class CounterController extends GetxController {
  // Reactive state for Obx
  final count = 0.obs;

  // Plain state for GetBuilder
  int taps = 0;

  void increment() {
    count.value++; // Obx rebuilds automatically
    taps++;
    update(); // GetBuilder rebuilds because we asked
  }
}

// In the UI:
Obx(() => Text('Count: ${controller.count.value}'));

GetBuilder<CounterController>(
  builder: (controller) => Text('Taps: ${controller.taps}'),
);
```

## Which one I use

- `Obx` for small, frequently changing values (loading flags, counters,
  selected tab) — less boilerplate, and the rebuild scope stays tiny.
- `GetBuilder` when several plain fields change together and I want one
  explicit refresh point after the update finishes, instead of a rebuild
  per field.

Keeping the reactive widget as small as possible matters: wrapping a whole
screen in `Obx` rebuilds the whole screen on every change.

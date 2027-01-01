# Loading, empty and error states in Flutter (GetX)

Every screen that loads data has four states, not one. Handling all four
is what makes an app feel finished instead of broken.

| State | When | What the user sees |
|---|---|---|
| Loading | First fetch in progress | Spinner or shimmer skeleton |
| Data | Fetch succeeded, items exist | The list / content |
| Empty | Fetch succeeded, zero items | Friendly message + next action |
| Error | Fetch failed (network, server, parse) | Plain-language message + Retry |

## Keep the state in the controller

```dart
class ProductController extends GetxController {
  final isLoading = true.obs;
  final errorMessage = RxnString(); // null = no error
  final products = <Product>[].obs;

  Future<void> load() async {
    isLoading.value = true;
    errorMessage.value = null;
    try {
      products.assignAll(await repository.fetchProducts());
    } on SocketException {
      errorMessage.value = 'No internet connection. Please retry.';
    } catch (_) {
      errorMessage.value = 'Something went wrong. Please retry.';
    } finally {
      isLoading.value = false;
    }
  }
}
```

## Render one state at a time

Check in this order — loading first, then error, then empty, then data:

```dart
Obx(() {
  if (controller.isLoading.value) {
    return const Center(child: CircularProgressIndicator());
  }
  if (controller.errorMessage.value != null) {
    return ErrorView(
      message: controller.errorMessage.value!,
      onRetry: controller.load,
    );
  }
  if (controller.products.isEmpty) {
    return const EmptyView(message: 'No products yet.');
  }
  return ListView.builder(
    itemCount: controller.products.length,
    itemBuilder: (_, i) => ProductTile(controller.products[i]),
  );
})
```

## Rules that prevent common bugs

- **Empty is not an error.** An empty list from a successful call means
  "nothing here yet", not "something failed". Different message, no retry.
- **Always stop loading.** Put `isLoading.value = false` in `finally`,
  so an exception cannot leave the spinner running forever.
- **Retry must re-run the same call** and clear the old error first,
  otherwise the error view flashes again before loading shows.
- **Refresh is not first load.** On pull-to-refresh, keep the old data
  visible with a small indicator instead of replacing the screen with a
  full-screen spinner.
- **Show a human message, log the technical one.** Users need "No
  internet connection", not a stack trace or an HTTP status code.
- **Guard against stale responses.** If the user leaves the screen or
  triggers a second load, ignore results that arrive after a newer call
  (a simple incrementing request id in the controller works).

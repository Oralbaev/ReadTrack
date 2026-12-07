# Regression trace

- Reproduced with `flutter test --no-pub --reporter expanded` while opening the book form from Details and trying to save.
- Error: `Bad state: Too many elements`.
- First project frame: `test/widget_test.dart:120:20` at the time of the failure, in the call to `scrollUntilVisible`.
- Cause: the default finder matched both the form scroll view and a scrollable inside a text field.
- Fix: locate the enclosing form scroll view explicitly before scrolling to Save book.
- Regression test: `details add returns the saved book and displays joined progress` in `test/widget_test.dart`. It exercises the saved route result, updated library entry, and catalogue/library join.

# Regression trace

The adaptive catalogue test reproduced a failure at exactly 600 logical pixels with enlarged text.

- Flutter test failure: expected one widget with key `results-grid`, found zero.
- First project stack frame at the time of the failure: `test/widget_test.dart:209:7`, in the grid assertion.
- The layout builder measured width after the outer horizontal padding had subtracted 24 pixels. This made the grid activate at 624 pixels.
- The fix moves padding inside the adaptive sliver, after it chooses the layout. The catalogue and library use the same component.
- Regression test `catalogue adapts to wide and narrow layouts with enlarged text` checks grid mode at 600, list mode at 599, and narrow layout at 360 without overflow.

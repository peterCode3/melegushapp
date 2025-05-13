import 'package:flutter/cupertino.dart';

List<String> statusTypes = [
  'initial',
  'on_hand',
  'manifest',
  'on_the_way',
  'shipped',
  'picked_up',
  'arrived',
  'handed_over',
  'complete',
];

extension DeliveryStatusTypeWrapper on String {
  String getLabel(BuildContext context) {
    return switch (this) {
      'on_hand' => 'On Hand',
      'manifest' => 'Manifest',
      'on_the_way' => 'On The Way',
      'shipped' => 'Shipped',
      'picked_up' => 'Picked Up',
      'arrived' => 'Arrived',
      'handed_over' => 'Handed Over',
      'initial' => 'Initial',
      'complete' => 'Complete',
      _ => this,
    };
  }
}

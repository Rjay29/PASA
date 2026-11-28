import 'item.dart';

class Msg {
  final String text;
  final bool mine;
  final bool simulated;
  Msg(this.text, this.mine, {this.simulated = false});
}

class Chat {
  final Item item;
  final List<Msg> msgs = [];
  String? meetup;
  bool agreed = false;
  Chat(this.item);
}
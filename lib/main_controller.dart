import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum BusType { regular, express }

class MainController extends GetxController {
  var selectedBusType = BusType.regular.obs;
  var selectedSeats = <int>[].obs;
  var bookedSeats = <int>[].obs;
  var totalPrice = 0.obs;
  var availableSeats = 0.obs;

  final int regularPrice = 85000;
  final int expressPrice = 150000;
  final int regularTotalSeats = 20;
  final int expressTotalSeats = 12;

  @override
  void onInit() {
    super.onInit();
    loadBookedSeats();
  }

  Future<void> loadBookedSeats() async {
    final prefs = await SharedPreferences.getInstance();
    final booked =
        prefs.getStringList(
          'bookedSeats_${selectedBusType.value.toString()}',
        ) ??
        [];
    bookedSeats.value = booked.map(int.parse).toList();
    calculateAvailableSeats();
  }

  Future<void> saveBookedSeats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'bookedSeats_${selectedBusType.value.toString()}',
      bookedSeats.map((seat) => seat.toString()).toList(),
    );
    calculateAvailableSeats();
    checkAndResetIfNoAvailability();
  }

  void calculateAvailableSeats() {
    final totalSeats = selectedBusType.value == BusType.regular
        ? regularTotalSeats
        : expressTotalSeats;
    availableSeats.value = totalSeats - bookedSeats.length;
  }

  Future<void> checkAndResetIfNoAvailability() async {
    if (availableSeats.value <= 0) {
      await resetCurrentBusTypeHistory();
    }
  }

  Future<void> resetCurrentBusTypeHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('bookedSeats_${selectedBusType.value.toString()}');
    bookedSeats.clear();
    calculateAvailableSeats();
  }

  Future<void> resetRegularHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('bookedSeats_${BusType.regular.toString()}');
    bookedSeats.clear();
    calculateAvailableSeats();
  }

  Future<void> resetExpressHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('bookedSeats_${BusType.express.toString()}');
    bookedSeats.clear();
    calculateAvailableSeats();
  }

  void changeBusType(BusType type) {
    selectedBusType.value = type;
    selectedSeats.clear();
    totalPrice.value = 0;
    loadBookedSeats();
  }

  void toggleSeat(int seatNumber) {
    if (bookedSeats.contains(seatNumber)) {
      return;
    }

    if (selectedSeats.contains(seatNumber)) {
      selectedSeats.remove(seatNumber);
    } else {
      selectedSeats.add(seatNumber);
    }
    calculateTotalPrice();
  }

  Future<void> confirmBooking() async {
    bookedSeats.addAll(selectedSeats);
    await saveBookedSeats();
    selectedSeats.clear();
    totalPrice.value = 0;
  }

  void calculateTotalPrice() {
    final pricePerSeat = selectedBusType.value == BusType.regular
        ? regularPrice
        : expressPrice;
    totalPrice.value = selectedSeats.length * pricePerSeat;
  }

  String formatPrice(int price) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(price);
  }

  String getSeatLabel(int seatNumber) {
    const seatsPerRow = 4;
    int rowIndex = seatNumber ~/ seatsPerRow;
    int seatIndex = seatNumber % seatsPerRow;
    String rowLabel = String.fromCharCode(65 + rowIndex);
    return '$rowLabel${seatIndex + 1}';
  }
}

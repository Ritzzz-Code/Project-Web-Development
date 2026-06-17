<%-- 
    Document   : RoomManagement
    Created on : 28 Apr 2026, 2:57:08 pm
    Author     : radil
--%>

<%@page contentType="text/html" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Room Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="style.css">
</head>
<body>

<div class="main-wrapper">
    <div class="booking-container">
        <div class="section-row">
            <div class="input-group">
                <label>Check-in Date</label>
                <input type="date" id="checkin" onchange="updateManagement()">
            </div>
            <div class="input-group">
                <label>Check-out Date</label>
                <input type="date" id="checkout" onchange="updateManagement()">
            </div>
        </div>

        <label>Number of Guests</label>
        <div class="guest-grid">
            <div class="guest-box">
                <label>Adults</label>
                <div class="counter"><button onclick="changeQty('adults', -1)">-</button><span id="adults">1</span><button onclick="changeQty('adults', 1)">+</button></div>
            </div>
            <div class="guest-box">
                <label>Children</label>
                <div class="counter"><button onclick="changeQty('kids', -1)">-</button><span id="kids">0</span><button onclick="changeQty('kids', 1)">+</button></div>
            </div>
            <div class="guest-box">
                <label>Infants</label>
                <div class="counter"><button onclick="changeQty('infants', -1)">-</button><span id="infants">0</span><button onclick="changeQty('infants', 1)">+</button></div>
            </div>
        </div>

        <label style="margin-top:20px">Room Type</label>
        <div class="room-grid">
            <div class="room-card selected" onclick="selectRoom(this, 299, 'Deluxe Room')">
                <h4>Deluxe Room</h4>
                <div class="room-price">RM299</div>
            </div>
            <div class="room-card" onclick="selectRoom(this, 449, 'Supreme Room')">
                <h4>Supreme Room</h4>
                <div class="room-price">RM449</div>
            </div>
            <div class="room-card" onclick="selectRoom(this, 699, 'Super Supreme Suite')">
                <h4>Super Supreme</h4>
                <div class="room-price">RM699</div>
            </div>
        </div>

        <div class="discount-row">
            <input type="checkbox" id="senior" onchange="updateManagement()">
            <label for="senior" style="margin:0">Senior Citizen (10% Discount)</label>
        </div>

        <label>Promo Code</label>
        <input type="text" id="promo" placeholder="Enter code" oninput="updateManagement()">
        
        <button class="continue-btn" onclick="alert('Booking Confirmed!')">Continue to Booking</button>
    </div>

    <div class="summary-panel">
        <h3>Booking Summary</h3>
        <div class="summary-item"><span>Room:</span> <b id="sum-room">Deluxe Room</b></div>
        <div class="summary-item"><span>Nights:</span> <b id="sum-nights">0</b></div>
        <div class="summary-item"><span>Base Price:</span> <b id="sum-base">RM0</b></div>
        <div id="discount-display" class="summary-item" style="color: green; display:none;">
            <span>Discount (10%):</span> <b id="sum-discount">-RM0</b>
        </div>
        <div class="total-price">
            Total: <span id="sum-total">RM299</span>
        </div>
    </div>
</div>

<script>
    let selectedPrice = 299;
    let roomName = "Deluxe Room";

    function changeQty(id, change) {
        let el = document.getElementById(id);
        let val = parseInt(el.innerText) + change;
        if (val >= 0) { el.innerText = val; updateManagement(); }
    }

    function selectRoom(el, price, name) {
        document.querySelectorAll('.room-card').forEach(c => c.classList.remove('selected'));
        el.classList.add('selected');
        selectedPrice = price;
        roomName = name;
        updateManagement();
    }

    function updateManagement() {
        const cin = new Date(document.getElementById('checkin').value);
        const cout = new Date(document.getElementById('checkout').value);
        const isSenior = document.getElementById('senior').checked;
        
        let nights = (cout - cin) / (1000 * 60 * 60 * 24);
        nights = nights > 0 ? nights : 0;

        let baseTotal = selectedPrice * (nights || 1); // Default to 1 night if no date
        let discount = isSenior ? baseTotal * 0.10 : 0;
        let finalTotal = baseTotal - discount;

        // Update UI
        document.getElementById('sum-room').innerText = roomName;
        document.getElementById('sum-nights').innerText = nights;
        document.getElementById('sum-base').innerText = "RM" + baseTotal.toFixed(2);
        document.getElementById('sum-total').innerText = "RM" + finalTotal.toFixed(2);
        
        const discDiv = document.getElementById('discount-display');
        if(discount > 0) {
            discDiv.style.display = 'flex';
            document.getElementById('sum-discount').innerText = "-RM" + discount.toFixed(2);
        } else {
            discDiv.style.display = 'none';
        }
    }
</script>

</body>
</html>

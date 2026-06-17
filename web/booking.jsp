<%@page contentType="text/html" pageEncoding="UTF-8"%>
<%@page import="com.lab.model.User"%>
<%@page import="com.lab.model.Booking"%>
<%@page import="com.lab.model.GuestDetails"%>
<%@page import="com.lab.dao.BookingDAO"%>
<%@page import="java.time.LocalDate"%>
<%@page import="java.time.temporal.ChronoUnit"%>
<%@page import="java.util.UUID"%>
<%@page import="java.util.List"%>
<%@page import="java.util.ArrayList"%>
<%@page import="java.util.HashMap"%>
<%@page import="java.util.Map"%>
<%
    User currentUser = (User) session.getAttribute("currentUser");
    if (currentUser == null) {
        response.sendRedirect("login.jsp");
        return;
    }

    Map<String, Double> roomPrices = new HashMap<>();
    roomPrices.put("Deluxe Room", 299.0);
    roomPrices.put("Supreme Room", 449.0);
    roomPrices.put("Super Supreme Suite", 699.0);

    Map<String, Double> bbSurcharge = new HashMap<>();
    bbSurcharge.put("Deluxe Room", 50.0);
    bbSurcharge.put("Supreme Room", 65.0);
    bbSurcharge.put("Super Supreme Suite", 85.0);

    String bookingError = null;
    boolean bookingSuccess = false;
    List<String> confirmedIds = new ArrayList<>();
    double grandTotal = 0;

    BookingDAO bookingDao = new BookingDAO();

    String checkInParam = request.getParameter("checkIn");
    String checkOutParam = request.getParameter("checkOut");

    LocalDate previewIn = LocalDate.now();
    LocalDate previewOut = previewIn.plusDays(1);
    if (checkInParam != null && !checkInParam.isEmpty()
            && checkOutParam != null && !checkOutParam.isEmpty()) {
        try {
            previewIn = LocalDate.parse(checkInParam);
            previewOut = LocalDate.parse(checkOutParam);
        } catch (Exception ignored) {
        }
    }

    boolean deluxeAvail = bookingDao.isRoomAvailable("Deluxe Room", previewIn, previewOut);
    boolean supremeAvail = bookingDao.isRoomAvailable("Supreme Room", previewIn, previewOut);
    boolean suiteAvail = bookingDao.isRoomAvailable("Super Supreme Suite", previewIn, previewOut);

    // ── POST: process multi-room booking ──
    if ("POST".equalsIgnoreCase(request.getMethod()) && "book".equals(request.getParameter("action"))) {
        try {
            String checkInStr = request.getParameter("checkIn");
            String checkOutStr = request.getParameter("checkOut");
            boolean isSenior = "yes".equals(request.getParameter("seniorDiscount"));

            // Guest contact info
            String firstName = request.getParameter("firstName") != null ? request.getParameter("firstName").trim() : "";
            String lastName = request.getParameter("lastName") != null ? request.getParameter("lastName").trim() : "";
            String guestEmail = request.getParameter("guestEmail") != null ? request.getParameter("guestEmail").trim() : "";
            String guestPhone = request.getParameter("guestPhone") != null ? request.getParameter("guestPhone").trim() : "";
            String specialReq = request.getParameter("specialRequests") != null ? request.getParameter("specialRequests") : "";
            int numAdults = 2, numChildren = 0;
            try {
                numAdults = Integer.parseInt(request.getParameter("numAdults"));
            } catch (Exception e2) {
            }
            try {
                numChildren = Integer.parseInt(request.getParameter("numChildren"));
            } catch (Exception e2) {
            }

            if (firstName.isEmpty() || lastName.isEmpty() || guestEmail.isEmpty() || guestPhone.isEmpty()) {
                bookingError = "Please fill in all guest information fields (first name, last name, email and phone).";
            } else {
                LocalDate checkIn = LocalDate.parse(checkInStr);
                LocalDate checkOut = LocalDate.parse(checkOutStr);

                if (!checkOut.isAfter(checkIn)) {
                    bookingError = "Check-out date must be after check-in date.";
                } else {
                    // Process each room slot (up to 5)
                    String[] roomTypes = request.getParameterValues("roomType");
                    String[] mealPlans = request.getParameterValues("mealPlan");

                    if (roomTypes == null || roomTypes.length == 0) {
                        bookingError = "Please select at least one room.";
                    } else {
                        long nights = ChronoUnit.DAYS.between(checkIn, checkOut);
                        boolean anyFailed = false;

                        for (int i = 0; i < roomTypes.length; i++) {
                            String roomType = roomTypes[i];
                            String mealPlan = (mealPlans != null && i < mealPlans.length) ? mealPlans[i] : "Room Only";

                            if (!bookingDao.isRoomAvailable(roomType, checkIn, checkOut)) {
                                bookingError = roomType + " is not available for the selected dates.";
                                anyFailed = true;
                                break;
                            }

                            double pricePerNight = roomPrices.getOrDefault(roomType, 299.0);
                            double bbExtra = "Bed & Breakfast".equals(mealPlan) ? bbSurcharge.getOrDefault(roomType, 50.0) : 0.0;
                            double baseTotal = nights * (pricePerNight + bbExtra);
                            double discount = isSenior ? baseTotal * 0.10 : 0;
                            double totalCost = baseTotal - discount;

                            String generatedId = "BK-" + UUID.randomUUID().toString().substring(0, 8).toUpperCase();
                            Booking booking = new Booking(generatedId, currentUser.getEmail(),
                                    "Raia Hotel", roomType, checkIn, checkOut, totalCost);
                            booking.setMealPlan(mealPlan);

                            if (bookingDao.createBooking(booking)) {
                                GuestDetails gd = new GuestDetails(generatedId, numAdults, numChildren, specialReq, mealPlan);
                                gd.setFirstName(firstName);
                                gd.setLastName(lastName);
                                gd.setContactEmail(guestEmail);
                                gd.setPhone(guestPhone);
                                bookingDao.saveGuestDetails(gd);
                                confirmedIds.add(generatedId);
                                grandTotal += totalCost;
                            } else {
                                bookingError = "Could not save booking for " + roomType + ". Check your database.";
                                anyFailed = true;
                                break;
                            }
                        }

                        if (!anyFailed && !confirmedIds.isEmpty()) {
                            bookingSuccess = true;
                            session.setAttribute("lastBookingId", confirmedIds.get(0));
                            session.setAttribute("lastBookingIds", confirmedIds);
                            session.setAttribute("lastBookingTotal", grandTotal);
                            session.setAttribute("lastBookingRoom", roomTypes[0]);
                            session.setAttribute("lastCheckIn", checkInStr);
                            session.setAttribute("lastCheckOut", checkOutStr);
                            session.setAttribute("lastNights", ChronoUnit.DAYS.between(checkIn, checkOut));
                            session.setAttribute("lastMealPlan", (mealPlans != null && mealPlans.length > 0) ? mealPlans[0] : "Room Only");
                            session.setAttribute("lastNumAdults", numAdults);
                            session.setAttribute("lastNumChildren", numChildren);
                            session.setAttribute("lastGuestName", firstName + " " + lastName);
                            session.setAttribute("lastGuestEmail", guestEmail);
                            session.setAttribute("lastGuestPhone", guestPhone);
                            session.setAttribute("totalRooms", confirmedIds.size());
                        }
                    }
                }
            }
        } catch (Exception e) {
            bookingError = "Invalid input: " + e.getMessage();
        }
    }

    List<Booking> userBookings = bookingDao.getBookingsByUser(currentUser.getEmail());
%>
<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>My Booking - Raia Hotel</title>
        <style>
            :root {
                --primary:#bfa393;
                --primary-hover:#aa8f80;
                --blue:#2563eb;
                --blue-light:#eff6ff;
                --green:#166534;
                --green-light:#f0fdf4;
                --red:#991b1b;
                --red-light:#fef2f2;
                --text:#0f172a;
                --muted:#64748b;
                --bg:#fdfbf7;
                --white:#ffffff;
                --border:#e2e8f0;
                --max:1260px;
            }
            *{
                box-sizing:border-box;
                margin:0;
                padding:0;
            }
            body{
                font-family:-apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif;
                background:var(--bg);
                color:var(--text);
                min-height:100vh;
            }

            /* Navbar */
            .navbar{
                max-width:var(--max);
                margin:0 auto;
                padding:1.25rem 2rem;
                display:flex;
                justify-content:space-between;
                align-items:center;
            }
            .logo{
                font-family:Georgia,serif;
                font-size:1.65rem;
                font-weight:500;
                text-decoration:none;
                color:var(--text);
            }
            .nav-menu{
                display:flex;
                gap:2rem;
                list-style:none;
            }
            .nav-item{
                text-decoration:none;
                color:var(--text);
                font-weight:500;
                font-size:.93rem;
            }
            .nav-item:hover{
                color:var(--blue);
            }
            .nav-right{
                display:flex;
                align-items:center;
                gap:1.2rem;
                font-size:.88rem;
            }
            .logout-link{
                color:#ef4444;
                font-weight:600;
                text-decoration:none;
            }
            .logout-link:hover{
                text-decoration:underline;
            }

            /* Page */
            .page{
                max-width:var(--max);
                margin:0 auto;
                padding:1.5rem 2rem 5rem;
            }
            .page-title{
                font-family:Georgia,serif;
                font-size:1.9rem;
                font-weight:500;
                margin-bottom:.3rem;
            }
            .page-sub{
                color:var(--muted);
                font-size:.92rem;
                margin-bottom:2rem;
            }

            /* Tabs */
            .tabs{
                display:flex;
                border-bottom:2px solid var(--border);
                margin-bottom:2rem;
            }
            .tab-btn{
                padding:.75rem 1.75rem;
                font-size:.93rem;
                font-weight:600;
                background:none;
                border:none;
                border-bottom:2px solid transparent;
                cursor:pointer;
                color:var(--muted);
                margin-bottom:-2px;
                transition:all .2s;
            }
            .tab-btn.active{
                color:var(--blue);
                border-bottom-color:var(--blue);
            }
            .tab-panel{
                display:none;
            }
            .tab-panel.active{
                display:block;
            }

            /* ── STEPS ── */
            .steps{
                display:flex;
                align-items:center;
                gap:0;
                margin-bottom:2rem;
            }
            .step{
                display:flex;
                align-items:center;
                gap:.5rem;
                font-size:.82rem;
                font-weight:600;
                color:var(--muted);
            }
            .step-num{
                width:26px;
                height:26px;
                border-radius:50%;
                background:#e2e8f0;
                color:var(--muted);
                display:flex;
                align-items:center;
                justify-content:center;
                font-size:.75rem;
                font-weight:700;
                flex-shrink:0;
                transition:all .2s;
            }
            .step.active .step-num{
                background:var(--blue);
                color:white;
            }
            .step.active{
                color:var(--blue);
            }
            .step.done .step-num{
                background:var(--green);
                color:white;
            }
            .step.done{
                color:var(--green);
            }
            .step-sep{
                flex:1;
                height:2px;
                background:#e2e8f0;
                margin:0 .75rem;
                max-width:60px;
            }

            /* Date bar */
            .date-step{
                background:var(--white);
                border:1px solid var(--border);
                border-radius:16px;
                padding:1.5rem;
                margin-bottom:1.5rem;
                display:flex;
                gap:1rem;
                align-items:flex-end;
                flex-wrap:wrap;
            }
            .date-step .fg{
                flex:1;
                min-width:140px;
            }
            .form-label{
                display:block;
                font-size:.78rem;
                font-weight:700;
                color:var(--muted);
                text-transform:uppercase;
                letter-spacing:.05em;
                margin-bottom:.4rem;
            }
            .input-ctrl{
                width:100%;
                padding:.75rem .9rem;
                border:1.5px solid var(--border);
                border-radius:10px;
                background:#f8fafc;
                font-size:.93rem;
                color:var(--text);
                outline:none;
                transition:border-color .2s;
            }
            .input-ctrl:focus{
                border-color:var(--blue);
                background:white;
            }
            .btn-check{
                padding:.75rem 1.5rem;
                background:var(--blue);
                color:white;
                border:none;
                border-radius:10px;
                font-weight:600;
                font-size:.9rem;
                cursor:pointer;
                white-space:nowrap;
                transition:background .2s;
            }
            .btn-check:hover{
                background:#1d4ed8;
            }

            /* Multi-room slots */
            .rooms-header{
                display:flex;
                justify-content:space-between;
                align-items:center;
                margin-bottom:1rem;
            }
            .rooms-label{
                font-size:.85rem;
                font-weight:700;
                color:var(--muted);
                text-transform:uppercase;
                letter-spacing:.05em;
            }
            .add-room-btn{
                display:flex;
                align-items:center;
                gap:.4rem;
                padding:.5rem 1rem;
                background:var(--blue-light);
                color:var(--blue);
                border:1.5px solid #bfdbfe;
                border-radius:8px;
                font-size:.82rem;
                font-weight:700;
                cursor:pointer;
                transition:all .2s;
            }
            .add-room-btn:hover{
                background:#dbeafe;
            }
            .add-room-btn:disabled{
                opacity:.4;
                cursor:not-allowed;
            }

            /* Room slot wrapper */
            .room-slot{
                background:var(--white);
                border:1px solid var(--border);
                border-radius:16px;
                margin-bottom:1.25rem;
                overflow:visible;
                position:relative;
            }
            .slot-header{
                display:flex;
                justify-content:space-between;
                align-items:center;
                padding:.75rem 1.25rem;
                background:#f8fafc;
                border-bottom:1px solid var(--border);
                border-radius:16px 16px 0 0;
            }
            .slot-title{
                font-size:.85rem;
                font-weight:700;
                color:var(--text);
            }
            .remove-slot{
                background:none;
                border:none;
                cursor:pointer;
                color:#ef4444;
                font-size:.8rem;
                font-weight:600;
                padding:.25rem .6rem;
                border-radius:6px;
                transition:background .2s;
            }
            .remove-slot:hover{
                background:#fef2f2;
            }

            /* Room card inside slot */
            .room-card{
                display:flex;
                transition:box-shadow .2s;
            }
            .room-card.unavailable{
                opacity:.55;
                pointer-events:none;
            }

            .room-img-wrap{
                width:200px;
                flex-shrink:0;
                position:relative;
                overflow:hidden;
                cursor:pointer;
                border-radius:0 0 0 16px;
            }
            .room-img-wrap img{
                width:100%;
                height:100%;
                object-fit:cover;
                transition:transform .35s;
            }
            .room-img-wrap:hover img{
                transform:scale(1.06);
            }
            .room-img-overlay{
                position:absolute;
                inset:0;
                background:rgba(15,23,42,0);
                display:flex;
                flex-direction:column;
                justify-content:flex-end;
                padding:.75rem;
                transition:background .25s;
            }
            .room-img-wrap:hover .room-img-overlay{
                background:rgba(15,23,42,.42);
            }
            .view-btn{
                opacity:0;
                transform:translateY(6px);
                transition:all .25s;
                background:white;
                color:var(--text);
                border:none;
                border-radius:8px;
                padding:.45rem .9rem;
                font-size:.78rem;
                font-weight:700;
                cursor:pointer;
                display:flex;
                align-items:center;
                gap:.35rem;
            }
            .room-img-wrap:hover .view-btn{
                opacity:1;
                transform:translateY(0);
            }
            .avail-pill{
                position:absolute;
                top:10px;
                left:10px;
                font-size:.68rem;
                font-weight:800;
                letter-spacing:.04em;
                padding:.2rem .55rem;
                border-radius:20px;
            }
            .pill-yes{
                background:#dcfce7;
                color:#166534;
            }
            .pill-no{
                background:#fee2e2;
                color:#991b1b;
            }

            /* Room body */
            .room-body{
                flex:1;
                padding:1.1rem 1.25rem;
                display:flex;
                flex-direction:column;
                gap:.4rem;
            }
            .room-name{
                font-size:1rem;
                font-weight:700;
            }
            .room-size-beds{
                font-size:.78rem;
                color:var(--muted);
                font-weight:600;
                display:flex;
                align-items:center;
                gap:.5rem;
            }
            .room-desc{
                font-size:.8rem;
                color:var(--muted);
                line-height:1.55;
            }

            /* Facilities icons row — like the picture */
            .facilities-row{
                display:flex;
                flex-wrap:wrap;
                gap:.4rem;
                margin-top:.2rem;
            }
            .fac-chip{
                display:flex;
                align-items:center;
                gap:.3rem;
                font-size:.74rem;
                font-weight:500;
                color:var(--text);
                background:#f1f5f9;
                border:1px solid var(--border);
                border-radius:20px;
                padding:.22rem .65rem;
            }
            .fac-chip svg{
                width:13px;
                height:13px;
                color:var(--muted);
                flex-shrink:0;
            }

            /* Bed info like the picture */
            .bed-info{
                font-size:.82rem;
                color:var(--text);
                display:flex;
                align-items:center;
                gap:.4rem;
                flex-wrap:wrap;
            }
            .bed-info svg{
                width:18px;
                height:18px;
                color:var(--muted);
            }
            .occupancy-row{
                display:flex;
                align-items:center;
                gap:.4rem;
                font-size:.8rem;
                color:var(--muted);
            }

            /* Price options */
            .price-options{
                display:flex;
                flex-direction:column;
                gap:.5rem;
                margin-top:.35rem;
            }
            .price-row{
                display:flex;
                align-items:center;
                justify-content:space-between;
                padding:.55rem .8rem;
                border:1.5px solid var(--border);
                border-radius:10px;
                cursor:pointer;
                transition:all .18s;
            }
            .price-row:hover{
                border-color:var(--blue);
                background:var(--blue-light);
            }
            .price-row.selected{
                border-color:var(--blue);
                background:var(--blue-light);
            }
            .price-row input[type=radio]{
                display:none;
            }
            .price-plan{
                font-size:.82rem;
                font-weight:600;
            }
            .price-plan small{
                font-weight:400;
                color:var(--muted);
                font-size:.75rem;
            }
            .price-amt{
                font-size:.95rem;
                font-weight:800;
                color:var(--blue);
            }
            .price-amt small{
                font-size:.7rem;
                font-weight:500;
                color:var(--muted);
            }

            /* More link */
            .more-link{
                font-size:.8rem;
                color:var(--blue);
                font-weight:600;
                cursor:pointer;
                text-decoration:none;
                margin-top:.2rem;
                display:inline-block;
            }
            .more-link:hover{
                text-decoration:underline;
            }

            /* ── STEP 2: Guest Info Card ── */
            .step-card{
                background:var(--white);
                border:1px solid var(--border);
                border-radius:16px;
                padding:1.5rem;
                margin-bottom:1.25rem;
            }
            .step-card-title{
                font-size:1rem;
                font-weight:700;
                margin-bottom:1.25rem;
                padding-bottom:.75rem;
                border-bottom:1px solid var(--border);
                display:flex;
                align-items:center;
                gap:.5rem;
            }
            .step-card-title svg{
                width:18px;
                height:18px;
                color:var(--blue);
            }
            .form-grid{
                display:grid;
                grid-template-columns:1fr 1fr;
                gap:1rem;
            }
            .form-grid .full{
                grid-column:1/-1;
            }
            select.input-ctrl{
                appearance:none;
                cursor:pointer;
            }
            textarea.input-ctrl{
                resize:vertical;
                min-height:70px;
            }
            .senior-row{
                display:flex;
                align-items:center;
                gap:.75rem;
                background:#fffbeb;
                border:1px solid #fde68a;
                border-radius:10px;
                padding:.75rem 1rem;
                font-size:.88rem;
                font-weight:500;
                cursor:pointer;
                margin-top:.5rem;
            }

            /* Summary box */
            .summary-box{
                background:#f8fafc;
                border:1px solid var(--border);
                border-radius:12px;
                padding:1rem 1.25rem;
                margin-bottom:1rem;
            }
            .summary-row{
                display:flex;
                justify-content:space-between;
                font-size:.85rem;
                padding:.3rem 0;
                border-bottom:1px solid var(--border);
            }
            .summary-row:last-child{
                border-bottom:none;
                font-weight:700;
                font-size:.95rem;
                padding-top:.6rem;
                color:var(--green);
            }

            /* Confirm button */
            .btn-confirm{
                width:100%;
                padding:1rem;
                margin-top:.75rem;
                background:var(--primary);
                color:white;
                border:none;
                border-radius:12px;
                font-size:1rem;
                font-weight:700;
                cursor:pointer;
                transition:background .2s;
                box-shadow:0 4px 14px rgba(191,163,147,.3);
            }
            .btn-confirm:hover{
                background:var(--primary-hover);
            }
            .btn-back{
                width:100%;
                padding:.85rem;
                margin-top:.5rem;
                background:white;
                color:var(--text);
                border:1.5px solid var(--border);
                border-radius:12px;
                font-size:.93rem;
                font-weight:600;
                cursor:pointer;
                transition:all .2s;
            }
            .btn-back:hover{
                border-color:var(--blue);
                color:var(--blue);
            }

            /* Alert */
            .alert{
                padding:.9rem 1.1rem;
                border-radius:10px;
                margin-bottom:1.25rem;
                font-size:.88rem;
                font-weight:500;
            }
            .alert-err{
                background:var(--red-light);
                color:var(--red);
                border:1px solid #fecaca;
            }

            /* Redirect overlay */
            .overlay{
                position:fixed;
                inset:0;
                background:rgba(15,23,42,.55);
                display:flex;
                align-items:center;
                justify-content:center;
                z-index:999;
            }
            .overlay-box{
                background:white;
                border-radius:20px;
                padding:2.5rem 2rem;
                text-align:center;
                max-width:380px;
                width:90%;
                box-shadow:0 20px 60px rgba(0,0,0,.2);
            }
            .overlay-box h3{
                font-family:Georgia,serif;
                font-size:1.35rem;
                color:var(--green);
                margin-bottom:.4rem;
            }
            .overlay-box p{
                color:var(--muted);
                font-size:.88rem;
                margin-bottom:1rem;
            }
            .ref-list{
                display:flex;
                flex-direction:column;
                gap:.35rem;
                margin-bottom:.75rem;
            }
            .ref-badge{
                font-family:monospace;
                font-size:.88rem;
                font-weight:700;
                color:#0369a1;
                background:#e0f2fe;
                padding:.28rem .7rem;
                border-radius:8px;
                display:inline-block;
            }
            .total-big{
                font-size:1.6rem;
                font-weight:800;
                color:var(--green);
                margin-bottom:1.25rem;
            }
            .prog-bar{
                width:100%;
                height:5px;
                background:#e2e8f0;
                border-radius:3px;
                overflow:hidden;
                margin-bottom:.6rem;
            }
            .prog-fill{
                height:100%;
                background:var(--green);
                animation:fill 2.6s linear forwards;
            }
            @keyframes fill{
                from{
                    width:0
                }
                to{
                    width:100%
                }
            }
            .redir-msg{
                font-size:.77rem;
                color:var(--muted);
            }

            /* ── GALLERY MODAL ── */
            .modal-bg{
                display:none;
                position:fixed;
                inset:0;
                background:rgba(10,15,28,.82);
                z-index:1000;
                align-items:center;
                justify-content:center;
                padding:1rem;
            }
            .modal-bg.open{
                display:flex;
            }
            .modal{
                background:white;
                border-radius:20px;
                max-width:860px;
                width:100%;
                max-height:90vh;
                overflow:hidden;
                display:flex;
                flex-direction:column;
                box-shadow:0 30px 80px rgba(0,0,0,.35);
            }
            .modal-header{
                display:flex;
                justify-content:space-between;
                align-items:center;
                padding:1.25rem 1.5rem;
                border-bottom:1px solid var(--border);
                flex-shrink:0;
            }
            .modal-title{
                font-family:Georgia,serif;
                font-size:1.2rem;
                font-weight:600;
            }
            .modal-close{
                background:none;
                border:none;
                cursor:pointer;
                font-size:1.4rem;
                color:var(--muted);
                width:36px;
                height:36px;
                border-radius:50%;
                display:flex;
                align-items:center;
                justify-content:center;
                transition:background .2s;
            }
            .modal-close:hover{
                background:#f1f5f9;
                color:var(--text);
            }
            .modal-body{
                display:flex;
                flex:1;
                overflow:hidden;
            }
            .gallery-col{
                width:55%;
                flex-shrink:0;
                display:flex;
                flex-direction:column;
            }
            .gallery-main{
                flex:1;
                overflow:hidden;
                position:relative;
                background:#0f172a;
                min-height:260px;
            }
            .gallery-main img{
                width:100%;
                height:100%;
                object-fit:cover;
                transition:opacity .3s;
            }
            .gallery-thumbs{
                display:flex;
                gap:.5rem;
                padding:.75rem;
                background:#f8fafc;
                border-top:1px solid var(--border);
                overflow-x:auto;
            }
            .thumb{
                width:64px;
                height:48px;
                border-radius:6px;
                overflow:hidden;
                cursor:pointer;
                border:2px solid transparent;
                flex-shrink:0;
                transition:border-color .2s;
            }
            .thumb.active{
                border-color:var(--blue);
            }
            .thumb img{
                width:100%;
                height:100%;
                object-fit:cover;
            }
            .info-col{
                flex:1;
                overflow-y:auto;
                padding:1.5rem;
                border-left:1px solid var(--border);
            }
            .info-room-name{
                font-family:Georgia,serif;
                font-size:1.2rem;
                font-weight:600;
                margin-bottom:.2rem;
            }
            .info-size{
                font-size:.79rem;
                color:var(--muted);
                font-weight:600;
                margin-bottom:1rem;
            }
            .info-section{
                margin-bottom:1.2rem;
            }
            .info-section-label{
                font-size:.72rem;
                font-weight:700;
                color:var(--muted);
                text-transform:uppercase;
                letter-spacing:.06em;
                margin-bottom:.5rem;
            }
            .info-desc{
                font-size:.84rem;
                color:var(--text);
                line-height:1.65;
            }
            .amenity-grid{
                display:grid;
                grid-template-columns:1fr 1fr;
                gap:.4rem;
            }
            .amenity-item{
                display:flex;
                align-items:center;
                gap:.45rem;
                font-size:.81rem;
                color:var(--text);
            }
            .amenity-item svg{
                width:14px;
                height:14px;
                color:#059669;
                flex-shrink:0;
            }
            .info-highlights{
                display:flex;
                flex-direction:column;
                gap:.4rem;
            }
            .highlight-item{
                display:flex;
                align-items:flex-start;
                gap:.5rem;
                font-size:.81rem;
                color:var(--text);
            }
            .highlight-item svg{
                width:14px;
                height:14px;
                color:var(--blue);
                flex-shrink:0;
                margin-top:.15rem;
            }

            /* History */
            .history-grid{
                display:flex;
                flex-direction:column;
                gap:1rem;
            }
            .hist-card{
                background:var(--white);
                border:1px solid var(--border);
                border-radius:16px;
                padding:1.25rem 1.5rem;
                display:flex;
                align-items:center;
                justify-content:space-between;
                gap:1rem;
                flex-wrap:wrap;
                transition:box-shadow .2s;
            }
            .hist-card:hover{
                box-shadow:0 4px 18px rgba(15,23,42,.06);
            }
            .hist-left{
                display:flex;
                align-items:center;
                gap:1rem;
            }
            .hist-icon{
                width:48px;
                height:48px;
                border-radius:12px;
                background:linear-gradient(135deg,#d4c4b8,#c4a898);
                display:flex;
                align-items:center;
                justify-content:center;
                flex-shrink:0;
            }
            .hist-icon svg{
                width:22px;
                height:22px;
                color:white;
            }
            .hist-id{
                font-family:monospace;
                font-size:.82rem;
                font-weight:700;
                color:#0369a1;
                background:#e0f2fe;
                padding:.18rem .5rem;
                border-radius:6px;
                margin-bottom:.3rem;
                display:inline-block;
            }
            .hist-room{
                font-weight:700;
                font-size:.93rem;
            }
            .hist-dates{
                font-size:.79rem;
                color:var(--muted);
                margin-top:.2rem;
            }
            .hist-right{
                text-align:right;
            }
            .hist-price{
                font-size:1.15rem;
                font-weight:800;
                color:var(--green);
            }
            .hist-meal{
                font-size:.77rem;
                color:var(--muted);
                margin-top:.2rem;
            }
            .empty-state{
                text-align:center;
                padding:4rem 1rem;
                color:var(--muted);
            }
            .empty-state svg{
                width:48px;
                height:48px;
                margin-bottom:1rem;
                opacity:.3;
                display:block;
                margin:0 auto 1rem;
            }

            @media(max-width:860px){
                .room-card{
                    flex-direction:column;
                }
                .room-img-wrap{
                    width:100%;
                    height:180px;
                    border-radius:0;
                }
                .form-grid{
                    grid-template-columns:1fr;
                }
                .modal-body{
                    flex-direction:column;
                }
                .gallery-col{
                    width:100%;
                    height:240px;
                }
                .info-col{
                    border-left:none;
                    border-top:1px solid var(--border);
                }
                .hist-card{
                    flex-direction:column;
                    align-items:flex-start;
                }
                .hist-right{
                    text-align:left;
                }
            }
        </style>
    </head>
    <body>

        <%-- Success overlay --%>
        <% if (bookingSuccess) {%>
        <div class="overlay">
            <div class="overlay-box">
                <h3>Booking<%= confirmedIds.size() > 1 ? "s" : ""%> Confirmed!</h3>
                <p><%= confirmedIds.size()%> room<%= confirmedIds.size() > 1 ? "s" : ""%> successfully reserved.</p>
                <div class="ref-list">
                    <% for (String bid : confirmedIds) {%>
                    <span class="ref-badge"><%= bid%></span>
                    <% }%>
                </div>
                <div class="total-big">RM <%= String.format("%.2f", grandTotal)%></div>
                <div class="prog-bar"><div class="prog-fill"></div></div>
                <div class="redir-msg">Redirecting to payment…</div>
            </div>
        </div>
        <script>setTimeout(function () {
        window.location.href = "payment.jsp";
    }, 2800);</script>
        <% }%>

        <%-- ══ GALLERY MODALS ══ --%>

        <!-- Deluxe Room Modal -->
        <div class="modal-bg" id="modal-deluxe">
            <div class="modal">
                <div class="modal-header">
                    <span class="modal-title">Deluxe Room</span>
                    <button class="modal-close" onclick="closeModal('modal-deluxe')">&#x2715;</button>
                </div>
                <div class="modal-body">
                    <div class="gallery-col">
                        <div class="gallery-main">
                            <img id="deluxe-main-img" src="https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800&q=80" alt="">
                        </div>
                        <div class="gallery-thumbs">
                            <div class="thumb active" onclick="setThumb('deluxe', 0, this)"><img src="https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('deluxe', 1, this)"><img src="https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('deluxe', 2, this)"><img src="https://images.unsplash.com/photo-1560185007-cde436f6a4d0?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('deluxe', 3, this)"><img src="https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=200&q=70" alt=""></div>
                        </div>
                    </div>
                    <div class="info-col">
                        <div class="info-room-name">Deluxe Room</div>
                        <div class="info-size">28 m²  ·  1 Queen Bed  ·  Max 2 Adults</div>
                        <div class="info-section">
                            <div class="info-section-label">About This Room</div>
                            <div class="info-desc">Comfortable and stylish with a plush Queen bed, premium bedding and modern en-suite bathroom with rain shower. Features a writing desk, satellite TV and blackout curtains. Perfect for couples or solo travellers.</div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Bed Configuration</div>
                            <div class="info-desc">1 large Queen bed — suitable for 2 adults</div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Highlights</div>
                            <div class="info-highlights">
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Queen bed with pillow-top mattress</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Private en-suite with rain shower</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Satellite TV · 80+ channels</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>City or pool view (subject to availability)</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Daily housekeeping</div>
                            </div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Amenities</div>
                            <div class="amenity-grid">
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Free WiFi</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Air Conditioning</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Mini Bar</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>In-Room Safe</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Hair Dryer</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Toiletries</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Coffee &amp; Tea</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Soundproofing</div>
                            </div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Pricing</div>
                            <div style="display:flex;gap:.75rem;flex-wrap:wrap;">
                                <div style="background:var(--blue-light);border:1px solid #bfdbfe;border-radius:10px;padding:.6rem 1rem;">
                                    <div style="font-size:.72rem;color:var(--muted);font-weight:600;">Room Only</div>
                                    <div style="font-size:1.1rem;font-weight:800;color:var(--blue);">RM299 <span style="font-size:.72rem;font-weight:500;">/night</span></div>
                                </div>
                                <div style="background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;padding:.6rem 1rem;">
                                    <div style="font-size:.72rem;color:var(--muted);font-weight:600;">Bed &amp; Breakfast</div>
                                    <div style="font-size:1.1rem;font-weight:800;color:var(--green);">RM349 <span style="font-size:.72rem;font-weight:500;">/night</span></div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Supreme Room Modal -->
        <div class="modal-bg" id="modal-supreme">
            <div class="modal">
                <div class="modal-header">
                    <span class="modal-title">Supreme Room</span>
                    <button class="modal-close" onclick="closeModal('modal-supreme')">&#x2715;</button>
                </div>
                <div class="modal-body">
                    <div class="gallery-col">
                        <div class="gallery-main">
                            <img id="supreme-main-img" src="https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800&q=80" alt="">
                        </div>
                        <div class="gallery-thumbs">
                            <div class="thumb active" onclick="setThumb('supreme', 0, this)"><img src="https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('supreme', 1, this)"><img src="https://images.unsplash.com/photo-1590490360182-c33d57733427?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('supreme', 2, this)"><img src="https://images.unsplash.com/photo-1571508601891-ca5e7a713859?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('supreme', 3, this)"><img src="https://images.unsplash.com/photo-1560185007-5f0bb1866cab?w=200&q=70" alt=""></div>
                        </div>
                    </div>
                    <div class="info-col">
                        <div class="info-room-name">Supreme Room</div>
                        <div class="info-size">35 m²  ·  1 King Bed  ·  Max 2 Adults</div>
                        <div class="info-section">
                            <div class="info-section-label">About This Room</div>
                            <div class="info-desc">Elevated luxury with a King bed dressed in Egyptian-cotton linen, marble bathroom with freestanding bathtub and separate rainfall shower. Panoramic floor-to-ceiling windows and a Nespresso machine complete the experience.</div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Bed Configuration</div>
                            <div class="info-desc">1 large King bed — suitable for 2 adults</div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Highlights</div>
                            <div class="info-highlights">
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>King bed · Egyptian-cotton linen</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Marble bathroom · bathtub + shower</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Floor-to-ceiling panoramic windows</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Nespresso machine &amp; premium minibar</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Smart TV with streaming apps</div>
                            </div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Amenities</div>
                            <div class="amenity-grid">
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Free WiFi</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Air Conditioning</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Freestanding Bathtub</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Nespresso Machine</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Premium Mini Bar</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>In-Room Safe</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Smart TV</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Soundproofing</div>
                            </div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Pricing</div>
                            <div style="display:flex;gap:.75rem;flex-wrap:wrap;">
                                <div style="background:var(--blue-light);border:1px solid #bfdbfe;border-radius:10px;padding:.6rem 1rem;">
                                    <div style="font-size:.72rem;color:var(--muted);font-weight:600;">Room Only</div>
                                    <div style="font-size:1.1rem;font-weight:800;color:var(--blue);">RM449 <span style="font-size:.72rem;font-weight:500;">/night</span></div>
                                </div>
                                <div style="background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;padding:.6rem 1rem;">
                                    <div style="font-size:.72rem;color:var(--muted);font-weight:600;">Bed &amp; Breakfast</div>
                                    <div style="font-size:1.1rem;font-weight:800;color:var(--green);">RM514 <span style="font-size:.72rem;font-weight:500;">/night</span></div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- Super Supreme Suite Modal -->
        <div class="modal-bg" id="modal-suite">
            <div class="modal">
                <div class="modal-header">
                    <span class="modal-title">Super Supreme Suite</span>
                    <button class="modal-close" onclick="closeModal('modal-suite')">&#x2715;</button>
                </div>
                <div class="modal-body">
                    <div class="gallery-col">
                        <div class="gallery-main">
                            <img id="suite-main-img" src="https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800&q=80" alt="">
                        </div>
                        <div class="gallery-thumbs">
                            <div class="thumb active" onclick="setThumb('suite', 0, this)"><img src="https://images.unsplash.com/photo-1582719508461-905c673771fd?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('suite', 1, this)"><img src="https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('suite', 2, this)"><img src="https://images.unsplash.com/photo-1613553507747-5f8d62ad5904?w=200&q=70" alt=""></div>
                            <div class="thumb" onclick="setThumb('suite', 3, this)"><img src="https://images.unsplash.com/photo-1596394516093-501ba68a0ba6?w=200&q=70" alt=""></div>
                        </div>
                    </div>
                    <div class="info-col">
                        <div class="info-room-name">Super Supreme Suite</div>
                        <div class="info-size">60 m²  ·  King Bed + Living Area  ·  Max 2 Adults</div>
                        <div class="info-section">
                            <div class="info-section-label">About This Suite</div>
                            <div class="info-desc">Our flagship suite with a separate living room, private jacuzzi, and panoramic city views from the top floor. King bed with Frette linen, dedicated butler service 24 hours and complimentary airport transfer included.</div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Bed Configuration</div>
                            <div class="info-desc">1 King bed (master bedroom) + sofa in living area</div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Suite Highlights</div>
                            <div class="info-highlights">
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Private in-room jacuzzi</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Separate living &amp; dining area</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>24-hour butler service</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>King bed with Frette linen</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Top-floor panoramic city view</div>
                                <div class="highlight-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Complimentary airport transfer</div>
                            </div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Amenities</div>
                            <div class="amenity-grid">
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Free WiFi</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Private Jacuzzi</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Butler Service</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Living Room</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Smart TV × 2</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Nespresso Machine</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Stocked Mini Bar</div>
                                <div class="amenity-item"><svg fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>Airport Transfer</div>
                            </div>
                        </div>
                        <div class="info-section">
                            <div class="info-section-label">Pricing</div>
                            <div style="display:flex;gap:.75rem;flex-wrap:wrap;">
                                <div style="background:var(--blue-light);border:1px solid #bfdbfe;border-radius:10px;padding:.6rem 1rem;">
                                    <div style="font-size:.72rem;color:var(--muted);font-weight:600;">Room Only</div>
                                    <div style="font-size:1.1rem;font-weight:800;color:var(--blue);">RM699 <span style="font-size:.72rem;font-weight:500;">/night</span></div>
                                </div>
                                <div style="background:#f0fdf4;border:1px solid #bbf7d0;border-radius:10px;padding:.6rem 1rem;">
                                    <div style="font-size:.72rem;color:var(--muted);font-weight:600;">Bed &amp; Breakfast</div>
                                    <div style="font-size:1.1rem;font-weight:800;color:var(--green);">RM784 <span style="font-size:.72rem;font-weight:500;">/night</span></div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>

        <!-- ═══════ PAGE ═══════ -->
        <header style="border-bottom:1px solid var(--border);background:white;">
            <nav class="navbar">
                <a href="index.html" class="logo">Raia Hotel</a>
                <ul class="nav-menu">
                    <li><a href="booking.jsp"      class="nav-item">My Bookings</a></li>
                    <li><a href="CreateReport.jsp" class="nav-item">Report Issue</a></li>
                </ul>
                <div class="nav-right">
                    Welcome, <strong><%= currentUser.getName()%></strong>
                    <a href="LogoutServlet" class="logout-link">Logout</a>
                </div>
            </nav>
        </header>

        <div class="page">
            <h1 class="page-title">My Bookings</h1>
            <p class="page-sub">Reserve your stay or view past reservations</p>

            <div class="tabs">
                <button class="tab-btn active" onclick="switchTab('new', this)">New Reservation</button>
                <button class="tab-btn" onclick="switchTab('history', this)">
                    Booking History
                    <% if (!userBookings.isEmpty()) {%>
                    &nbsp;<span style="background:#2563eb;color:white;font-size:.7rem;padding:.1rem .45rem;border-radius:20px;"><%= userBookings.size()%></span>
                    <% } %>
                </button>
            </div>

            <!-- ══ NEW RESERVATION ══ -->
            <div id="tab-new" class="tab-panel active">

                <!-- Step indicator -->
                <div class="steps" id="stepIndicator">
                    <div class="step active" id="step1ind"><div class="step-num">1</div> Select Rooms</div>
                    <div class="step-sep"></div>
                    <div class="step" id="step2ind"><div class="step-num">2</div> Guest Details</div>
                    <div class="step-sep"></div>
                    <div class="step" id="step3ind"><div class="step-num">3</div> Confirm &amp; Pay</div>
                </div>

                <% if (bookingError != null) {%>
                <div class="alert alert-err"><%= bookingError%></div>
                <% }%>

                <!-- ─── STEP 1: Room Selection ─── -->
                <div id="stepPanel1">
                    <form action="booking.jsp" method="GET" id="availForm">
                        <div class="date-step">
                            <div class="fg">
                                <label class="form-label">Check-In</label>
                                <input type="date" name="checkIn" id="checkIn" class="input-ctrl"
                                       value="<%= checkInParam != null ? checkInParam : ""%>" required>
                            </div>
                            <div class="fg">
                                <label class="form-label">Check-Out</label>
                                <input type="date" name="checkOut" id="checkOut" class="input-ctrl"
                                       value="<%= checkOutParam != null ? checkOutParam : ""%>" required>
                            </div>
                            <button type="submit" class="btn-check">Check Availability</button>
                        </div>
                    </form>

                    <div class="rooms-header">
                        <span class="rooms-label">Select Your Room(s) — up to 5</span>
                        <button type="button" class="add-room-btn" id="addRoomBtn" onclick="addRoomSlot()">
                            <svg width="14" height="14" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M12 4v16m8-8H4"/>
                            </svg>
                            Add Another Room
                        </button>
                    </div>

                    <div id="roomSlots"></div>

                    <button type="button" class="btn-confirm" onclick="goToStep2()">
                        Continue to Guest Details →
                    </button>
                </div>

                <!-- ─── STEP 2: Guest Details + Summary ─── -->
                <div id="stepPanel2" style="display:none;">
                    <form action="booking.jsp" method="POST" id="bookingForm">
                        <input type="hidden" name="action"   value="book">
                        <input type="hidden" name="checkIn"  id="hCheckIn"  value="<%= checkInParam != null ? checkInParam : ""%>">
                        <input type="hidden" name="checkOut" id="hCheckOut" value="<%= checkOutParam != null ? checkOutParam : ""%>">
                        <div id="hiddenRoomInputs"></div>

                        <!-- Guest Contact Info -->
                        <div class="step-card">
                            <div class="step-card-title">
                                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                      d="M16 7a4 4 0 11-8 0 4 4 0 018 0zM12 14a7 7 0 00-7 7h14a7 7 0 00-7-7z"/>
                                </svg>
                                Guest Contact Information
                            </div>
                            <div class="form-grid">
                                <div>
                                    <label class="form-label">First Name *</label>
                                    <input type="text" name="firstName" class="input-ctrl" placeholder="e.g. Ahmad" required>
                                </div>
                                <div>
                                    <label class="form-label">Last Name *</label>
                                    <input type="text" name="lastName" class="input-ctrl" placeholder="e.g. bin Ali" required>
                                </div>
                                <div>
                                    <label class="form-label">Email Address *</label>
                                    <input type="email" name="guestEmail" class="input-ctrl" placeholder="e.g. ahmad@email.com"
                                           value="<%= currentUser.getEmail()%>" required>
                                </div>
                                <div>
                                    <label class="form-label">Phone Number *</label>
                                    <input type="tel" name="guestPhone" class="input-ctrl" placeholder="e.g. 0123456789" required>
                                </div>
                            </div>
                        </div>

                        <!-- Stay Details -->
                        <div class="step-card">
                            <div class="step-card-title">
                                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                      d="M17 20h5v-2a3 3 0 00-5.356-1.857M17 20H7m10 0v-2c0-.656-.126-1.283-.356-1.857M7 20H2v-2a3 3 0 015.356-1.857M7 20v-2c0-.656.126-1.283.356-1.857m0 0a5.002 5.002 0 019.288 0M15 7a3 3 0 11-6 0 3 3 0 016 0z"/>
                                </svg>
                                Number of Guests
                            </div>
                            <div class="form-grid">
                                <div>
                                    <label class="form-label">Adults</label>
                                    <select name="numAdults" class="input-ctrl">
                                        <option value="1">1 Adult</option>
                                        <option value="2" selected>2 Adults</option>
                                        <option value="3">3 Adults</option>
                                        <option value="4">4 Adults</option>
                                        <option value="5">5 Adults</option>
                                    </select>
                                </div>
                                <div>
                                    <label class="form-label">Children</label>
                                    <select name="numChildren" class="input-ctrl">
                                        <option value="0" selected>No Children</option>
                                        <option value="1">1 Child</option>
                                        <option value="2">2 Children</option>
                                        <option value="3">3 Children</option>
                                    </select>
                                </div>
                                <div class="full">
                                    <label class="form-label">Special Requests (optional)</label>
                                    <textarea name="specialRequests" class="input-ctrl"
                                              placeholder="e.g. High floor, extra pillow, late check-in, anniversary setup…"></textarea>
                                </div>
                                <div class="full">
                                    <label class="senior-row">
                                        <input type="checkbox" name="seniorDiscount" value="yes" id="seniorChk">
                                        Senior Citizen discount — 10% off total
                                    </label>
                                </div>
                            </div>
                        </div>

                        <!-- Booking Summary -->
                        <div class="step-card">
                            <div class="step-card-title">
                                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2"
                                      d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/>
                                </svg>
                                Booking Summary
                            </div>
                            <div class="summary-box" id="summaryBox">
                                <!-- Filled by JS -->
                            </div>
                            <p style="font-size:.78rem;color:var(--muted);margin-bottom:.75rem;">
                                By confirming, you agree to our cancellation policy. Full payment is required at checkout.
                            </p>
                            <button type="submit" class="btn-confirm" id="confirmBtn">
                                Confirm &amp; Proceed to Payment →
                            </button>
                            <button type="button" class="btn-back" onclick="goToStep1()">← Back to Room Selection</button>
                        </div>
                    </form>
                </div>

            </div><!-- /tab-new -->

            <!-- ══ BOOKING HISTORY ══ -->
            <div id="tab-history" class="tab-panel">
                <% if (userBookings == null || userBookings.isEmpty()) { %>
                <div class="empty-state">
                    <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                    <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.5"
                          d="M9 5H7a2 2 0 00-2 2v12a2 2 0 002 2h10a2 2 0 002-2V7a2 2 0 00-2-2h-2M9 5a2 2 0 002 2h2a2 2 0 002-2M9 5a2 2 0 012-2h2a2 2 0 012 2"/>
                    </svg>
                    <p>No bookings yet. Make your first reservation!</p>
                </div>
                <% } else { %>
                <div class="history-grid">
                    <% for (Booking b : userBookings) {
              long nights = ChronoUnit.DAYS.between(b.getCheckInDate(), b.getCheckOutDate());%>
                    <div class="hist-card">
                        <div class="hist-left">
                            <div class="hist-icon">
                                <svg fill="none" stroke="currentColor" viewBox="0 0 24 24">
                                <path stroke-linecap="round" stroke-linejoin="round" stroke-width="1.8"
                                      d="M3 12l2-2m0 0l7-7 7 7M5 10v10a1 1 0 001 1h3m10-11l2 2m-2-2v10a1 1 0 01-1 1h-3m-6 0a1 1 0 001-1v-4a1 1 0 011-1h2a1 1 0 011 1v4a1 1 0 001 1m-6 0h6"/>
                                </svg>
                            </div>
                            <div>
                                <span class="hist-id"><%= b.getBookingId()%></span>
                                <div class="hist-room"><%= b.getRoomType()%></div>
                                <div class="hist-dates">
                                    <%= b.getCheckInDate()%> → <%= b.getCheckOutDate()%>
                                    &nbsp;·&nbsp; <%= nights%> night<%= nights != 1 ? "s" : ""%>
                                </div>
                            </div>
                        </div>
                        <div class="hist-right">
                            <div class="hist-price">RM <%= String.format("%.2f", b.getTotalCost())%></div>
                            <div class="hist-meal"><%= b.getMealPlan() != null ? b.getMealPlan() : "Room Only"%></div>
                        </div>
                    </div>
                    <% } %>
                </div>
                <% }%>
            </div>

        </div>

        <script>
        // ── Room data ──
            var ROOMS = [
                {
                    key: 'deluxe', name: 'Deluxe Room', size: '28 m²', bed: '1 Queen Bed',
                    img: 'https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=500&q=80',
                    avail: <%= deluxeAvail%>,
                    priceRO: 299, priceBB: 349,
                    facs: ['Free WiFi', 'Air Conditioning', 'Private Bathroom', 'Satellite TV', 'Mini Bar', 'Soundproofing'],
                    modal: 'modal-deluxe'
                },
                {
                    key: 'supreme', name: 'Supreme Room', size: '35 m²', bed: '1 King Bed',
                    img: 'https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=500&q=80',
                    avail: <%= supremeAvail%>,
                    priceRO: 449, priceBB: 514,
                    facs: ['Free WiFi', 'Air Conditioning', 'Private Bathroom', 'Bathtub', 'Smart TV', 'Nespresso', 'Soundproofing'],
                    modal: 'modal-supreme'
                },
                {
                    key: 'suite', name: 'Super Supreme Suite', size: '60 m²', bed: 'King Bed + Living Area',
                    img: 'https://images.unsplash.com/photo-1582719508461-905c673771fd?w=500&q=80',
                    avail: <%= suiteAvail%>,
                    priceRO: 699, priceBB: 784,
                    facs: ['Free WiFi', 'Air Conditioning', 'Private Jacuzzi', 'Butler Service', 'Smart TV ×2', 'Living Room', 'Airport Transfer'],
                    modal: 'modal-suite'
                }
            ];

            var slotCount = 0;
            var MAX_SLOTS = 5;

        // Icon SVGs for facilities
            var FAC_ICONS = {
                'Free WiFi': '<svg width="13" height="13" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M8.111 16.404a5.5 5.5 0 017.778 0M12 20h.01m-7.08-7.071c3.904-3.905 10.236-3.905 14.141 0M1.394 9.393c5.857-5.857 15.355-5.857 21.213 0"/></svg>',
                'Air Conditioning': '<svg width="13" height="13" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M9.75 17L9 20l-1 1h8l-1-1-.75-3M3 13h18M5 17H3a2 2 0 01-2-2V5a2 2 0 012-2h14a2 2 0 012 2v10a2 2 0 01-2 2h-2"/></svg>',
                'default': '<svg width="13" height="13" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M5 13l4 4L19 7"/></svg>'
            };

            function getIcon(fac) {
                return FAC_ICONS[fac] || FAC_ICONS['default'];
            }

            function buildRoomCard(room, slotId) {
                var unavailClass = room.avail ? '' : 'unavailable';
                var pillClass = room.avail ? 'pill-yes' : 'pill-no';
                var pillText = room.avail ? 'AVAILABLE' : 'UNAVAILABLE';

                var facs = room.facs.map(function (f) {
                    return '<span class="fac-chip">' + getIcon(f) + f + '</span>';
                }).join('');

                return '<div class="room-card ' + unavailClass + '" id="card-' + room.key + '-' + slotId + '">' +
                        '<div class="room-img-wrap" onclick="openModal(\'' + room.modal + '\')">' +
                        '<img src="' + room.img + '" alt="' + room.name + '">' +
                        '<div class="room-img-overlay">' +
                        '<button class="view-btn" type="button">' +
                        '<svg width="13" height="13" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M15 12a3 3 0 11-6 0 3 3 0 016 0z"/><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2.5" d="M2.458 12C3.732 7.943 7.523 5 12 5c4.478 0 8.268 2.943 9.542 7-1.274 4.057-5.064 7-9.542 7-4.477 0-8.268-2.943-9.542-7z"/></svg>' +
                        'View Room' +
                        '</button>' +
                        '</div>' +
                        '<span class="avail-pill ' + pillClass + '">' + pillText + '</span>' +
                        '</div>' +
                        '<div class="room-body">' +
                        '<div class="room-name">' + room.name + '</div>' +
                        '<div class="room-size-beds">' +
                        '<svg width="14" height="14" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 8V4m0 0h4M4 4l5 5m11-1V4m0 0h-4m4 0l-5 5M4 16v4m0 0h4m-4 0l5-5m11 5v-4m0 4h-4m4 0l-5-5"/></svg>' +
                        room.size + '&nbsp;·&nbsp;' +
                        '<svg width="14" height="14" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M3 12h18M3 12V8a1 1 0 011-1h4a1 1 0 011 1v4M3 12v5m18-5v5m0-5V8a1 1 0 00-1-1h-4a1 1 0 00-1 1v4"/></svg>' +
                        room.bed +
                        '</div>' +
                        '<div class="facilities-row">' + facs + '</div>' +
                        '<a class="more-link" onclick="openModal(\'' + room.modal + '\');return false;">More details &amp; photos →</a>' +
                        '<div class="price-options">' +
                        '<label class="price-row selected" onclick="pickPlan(this,\'' + slotId + '\',\'' + room.name + '\',\'Room Only\')">' +
                        '<input type="radio" name="planRO_' + slotId + '" checked>' +
                        '<span class="price-plan">Room Only <small>— No meals</small></span>' +
                        '<span class="price-amt">RM' + room.priceRO + ' <small>/night</small></span>' +
                        '</label>' +
                        '<label class="price-row" onclick="pickPlan(this,\'' + slotId + '\',\'' + room.name + '\',\'Bed &amp; Breakfast\')">' +
                        '<input type="radio" name="planRO_' + slotId + '">' +
                        '<span class="price-plan">Bed &amp; Breakfast <small>— Breakfast incl.</small></span>' +
                        '<span class="price-amt">RM' + room.priceBB + ' <small>/night</small></span>' +
                        '</label>' +
                        '</div>' +
                        '</div>' +
                        '</div>';
            }

            function addRoomSlot(preselect) {
                if (slotCount >= MAX_SLOTS)
                    return;
                slotCount++;
                var id = slotCount;
                var container = document.getElementById('roomSlots');
                var div = document.createElement('div');
                div.className = 'room-slot';
                div.id = 'slot-' + id;

                var removeBtn = slotCount > 1
                        ? '<button type="button" class="remove-slot" onclick="removeSlot(' + id + ')">✕ Remove</button>'
                        : '';

                // Build room type selector tabs
                var tabs = ROOMS.map(function (r, idx) {
                    var sel = (preselect ? preselect === r.key : idx === 0) ? 'background:var(--blue);color:white;' : '';
                    return '<button type="button" style="padding:.4rem .9rem;border-radius:8px;font-size:.8rem;font-weight:600;border:1.5px solid var(--border);cursor:pointer;transition:all .2s;' + sel + '" ' +
                            'onclick="selectRoomType(' + id + ',\'' + r.key + '\',this)">' + r.name + '</button>';
                }).join('');

                div.innerHTML =
                        '<div class="slot-header">' +
                        '<span class="slot-title">Room ' + id + '</span>' +
                        '<div style="display:flex;align-items:center;gap:.5rem;">' + tabs + removeBtn + '</div>' +
                        '</div>' +
                        '<div id="slotBody-' + id + '"></div>';

                container.appendChild(div);

                // Render first room by default
                var defaultRoom = preselect ? ROOMS.find(function (r) {
                    return r.key === preselect;
                }) : ROOMS[0];
                renderRoomInSlot(id, defaultRoom || ROOMS[0]);

                // Store selection
                div.dataset.roomName = defaultRoom ? defaultRoom.name : ROOMS[0].name;
                div.dataset.mealPlan = 'Room Only';

                updateAddBtn();
            }

            function renderRoomInSlot(slotId, room) {
                document.getElementById('slotBody-' + slotId).innerHTML = buildRoomCard(room, slotId);
            }

            function selectRoomType(slotId, roomKey, btn) {
                var room = ROOMS.find(function (r) {
                    return r.key === roomKey;
                });
                if (!room)
                    return;
                renderRoomInSlot(slotId, room);
                document.getElementById('slot-' + slotId).dataset.roomName = room.name;
                document.getElementById('slot-' + slotId).dataset.mealPlan = 'Room Only';
                // Update tab styles
                btn.closest('.slot-header').querySelectorAll('button').forEach(function (b) {
                    if (!b.classList.contains('remove-slot')) {
                        b.style.background = '';
                        b.style.color = '';
                    }
                });
                btn.style.background = 'var(--blue)';
                btn.style.color = 'white';
            }

            function pickPlan(label, slotId, roomName, meal) {
                var card = label.closest('.room-card');
                card.querySelectorAll('.price-row').forEach(function (r) {
                    r.classList.remove('selected');
                });
                label.classList.add('selected');
                document.getElementById('slot-' + slotId).dataset.roomName = roomName;
                document.getElementById('slot-' + slotId).dataset.mealPlan = meal.replace('&amp;', '&');
            }

            function removeSlot(id) {
                var el = document.getElementById('slot-' + id);
                if (el)
                    el.remove();
                slotCount--;
                // Renumber slot titles
                var slots = document.querySelectorAll('.room-slot');
                slots.forEach(function (s, i) {
                    s.querySelector('.slot-title').textContent = 'Room ' + (i + 1);
                });
                updateAddBtn();
            }

            function updateAddBtn() {
                document.getElementById('addRoomBtn').disabled = (slotCount >= MAX_SLOTS);
            }

        // ── Step navigation ──
            var PRICES = {
                'Deluxe Room': {'Room Only': 299, 'Bed & Breakfast': 349},
                'Supreme Room': {'Room Only': 449, 'Bed & Breakfast': 514},
                'Super Supreme Suite': {'Room Only': 699, 'Bed & Breakfast': 784}
            };

            function goToStep2() {
                var ci = document.getElementById('checkIn').value;
                var co = document.getElementById('checkOut').value;
                if (!ci || !co) {
                    alert('Please select check-in and check-out dates first.');
                    return;
                }

                var slots = document.querySelectorAll('.room-slot');
                if (slots.length === 0) {
                    alert('Please add at least one room.');
                    return;
                }

                // Compute nights
                var d1 = new Date(ci), d2 = new Date(co);
                var nights = Math.round((d2 - d1) / 86400000);
                if (nights <= 0) {
                    alert('Check-out must be after check-in.');
                    return;
                }

                // Build hidden inputs and summary
                var hiddenDiv = document.getElementById('hiddenRoomInputs');
                hiddenDiv.innerHTML = '';
                var summaryHTML = '';
                var grandTotal = 0;

                document.getElementById('hCheckIn').value = ci;
                document.getElementById('hCheckOut').value = co;

                slots.forEach(function (slot, idx) {
                    var rName = slot.dataset.roomName || 'Deluxe Room';
                    var mPlan = slot.dataset.mealPlan || 'Room Only';

                    var inp1 = document.createElement('input');
                    inp1.type = 'hidden';
                    inp1.name = 'roomType';
                    inp1.value = rName;
                    hiddenDiv.appendChild(inp1);

                    var inp2 = document.createElement('input');
                    inp2.type = 'hidden';
                    inp2.name = 'mealPlan';
                    inp2.value = mPlan;
                    hiddenDiv.appendChild(inp2);

                    var price = (PRICES[rName] && PRICES[rName][mPlan]) ? PRICES[rName][mPlan] : 299;
                    var subtotal = price * nights;
                    grandTotal += subtotal;

                    summaryHTML += '<div class="summary-row"><span>Room ' + (idx + 1) + ': ' + rName + ' (' + mPlan + ')</span>' +
                            '<span>RM' + subtotal.toFixed(2) + '</span></div>';
                });

                summaryHTML += '<div class="summary-row"><span>Check-In / Check-Out</span><span>' + ci + ' → ' + co + '</span></div>';
                summaryHTML += '<div class="summary-row"><span>Duration</span><span>' + nights + ' night' + (nights > 1 ? 's' : '') + '</span></div>';
                summaryHTML += '<div class="summary-row"><span>Grand Total</span><span>RM' + grandTotal.toFixed(2) + '</span></div>';

                document.getElementById('summaryBox').innerHTML = summaryHTML;

                // Switch panels
                document.getElementById('stepPanel1').style.display = 'none';
                document.getElementById('stepPanel2').style.display = 'block';
                document.getElementById('step1ind').classList.remove('active');
                document.getElementById('step1ind').classList.add('done');
                document.getElementById('step2ind').classList.add('active');
                window.scrollTo({top: 0, behavior: 'smooth'});
            }

            function goToStep1() {
                document.getElementById('stepPanel2').style.display = 'none';
                document.getElementById('stepPanel1').style.display = 'block';
                document.getElementById('step2ind').classList.remove('active');
                document.getElementById('step1ind').classList.remove('done');
                document.getElementById('step1ind').classList.add('active');
            }

            document.getElementById('bookingForm').addEventListener('submit', function () {
                document.getElementById('confirmBtn').disabled = true;
                document.getElementById('confirmBtn').textContent = 'Processing…';
            });

        // Tabs
            function switchTab(name, btn) {
                document.querySelectorAll('.tab-panel').forEach(function (p) {
                    p.classList.remove('active');
                });
                document.querySelectorAll('.tab-btn').forEach(function (b) {
                    b.classList.remove('active');
                });
                document.getElementById('tab-' + name).classList.add('active');
                btn.classList.add('active');
            }

        // Gallery
            var galleryImages = {
                deluxe: ['https://images.unsplash.com/photo-1631049307264-da0ec9d70304?w=800&q=80', 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=800&q=80', 'https://images.unsplash.com/photo-1560185007-cde436f6a4d0?w=800&q=80', 'https://images.unsplash.com/photo-1584132967334-10e028bd69f7?w=800&q=80'],
                supreme: ['https://images.unsplash.com/photo-1618773928121-c32242e63f39?w=800&q=80', 'https://images.unsplash.com/photo-1590490360182-c33d57733427?w=800&q=80', 'https://images.unsplash.com/photo-1571508601891-ca5e7a713859?w=800&q=80', 'https://images.unsplash.com/photo-1560185007-5f0bb1866cab?w=800&q=80'],
                suite: ['https://images.unsplash.com/photo-1582719508461-905c673771fd?w=800&q=80', 'https://images.unsplash.com/photo-1578683010236-d716f9a3f461?w=800&q=80', 'https://images.unsplash.com/photo-1613553507747-5f8d62ad5904?w=800&q=80', 'https://images.unsplash.com/photo-1596394516093-501ba68a0ba6?w=800&q=80']
            };
            function openModal(id) {
                document.getElementById(id).classList.add('open');
                document.body.style.overflow = 'hidden';
            }
            function closeModal(id) {
                document.getElementById(id).classList.remove('open');
                document.body.style.overflow = '';
            }
            document.querySelectorAll('.modal-bg').forEach(function (bg) {
                bg.addEventListener('click', function (e) {
                    if (e.target === bg)
                        closeModal(bg.id);
                });
            });
            document.addEventListener('keydown', function (e) {
                if (e.key === 'Escape')
                    document.querySelectorAll('.modal-bg.open').forEach(function (m) {
                        closeModal(m.id);
                    });
            });
            function setThumb(room, idx, el) {
                document.getElementById(room + '-main-img').src = galleryImages[room][idx];
                el.closest('.gallery-thumbs').querySelectorAll('.thumb').forEach(function (t) {
                    t.classList.remove('active');
                });
                el.classList.add('active');
            }

        // Date constraints
            var today = new Date().toISOString().split('T')[0];
            document.getElementById('checkIn').min = today;
            document.getElementById('checkOut').min = today;
            document.getElementById('checkIn').addEventListener('change', function () {
                document.getElementById('checkOut').min = this.value;
                if (document.getElementById('checkOut').value < this.value)
                    document.getElementById('checkOut').value = '';
            });

        // Init first slot on load
            addRoomSlot();
        </script>
    </body>
</html>

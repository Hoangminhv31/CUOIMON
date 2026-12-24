(() => {
    const mapEl = document.getElementById('delivery-live-map');
    if (!mapEl || !window.L) return;

    const statusEl = document.getElementById('shipper-live-status');
    const address = (mapEl.dataset.deliveryAddress || '').trim();
    const defaultCenter = [10.9574, 106.8427]; // Biên Hòa, Đồng Nai

    const map = L.map(mapEl, { zoomControl: true }).setView(defaultCenter, 13);
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        maxZoom: 19,
        attribution: '&copy; OpenStreetMap'
    }).addTo(map);

    const customerIcon = L.divIcon({
        className: 'moc-map-pin moc-pin-customer',
        html: '<span>Khách</span>',
        iconSize: [54, 26],
        iconAnchor: [27, 13]
    });
    const shipperIcon = L.divIcon({
        className: 'moc-map-pin moc-pin-shipper',
        html: '<span>Shipper</span>',
        iconSize: [64, 28],
        iconAnchor: [32, 14]
    });

    let customerLatLng = null;
    let customerMarker = null;
    let shipperMarker = null;
    let routeLine = null;

    function setCustomerPoint(lat, lng, label) {
        customerLatLng = [lat, lng];
        if (!customerMarker) {
            customerMarker = L.marker(customerLatLng, { icon: customerIcon }).addTo(map).bindPopup(label || 'Điểm giao hàng');
        } else {
            customerMarker.setLatLng(customerLatLng);
        }
        if (!shipperMarker) {
            map.setView(customerLatLng, 15);
        } else {
            updateRoute();
        }
    }

    function updateRoute() {
        if (!shipperMarker || !customerLatLng) return;
        const points = [shipperMarker.getLatLng(), L.latLng(customerLatLng[0], customerLatLng[1])];
        if (!routeLine) {
            routeLine = L.polyline(points, { color: '#dfa767', weight: 4, dashArray: '8 6' }).addTo(map);
        } else {
            routeLine.setLatLngs(points);
        }
        map.fitBounds(L.latLngBounds(points).pad(0.25), { maxZoom: 16 });
    }

    if (address) {
        fetch(`https://nominatim.openstreetmap.org/search?format=jsonv2&limit=1&q=${encodeURIComponent(address)}`)
            .then(r => r.ok ? r.json() : [])
            .then(results => {
                if (Array.isArray(results) && results.length > 0) {
                    setCustomerPoint(parseFloat(results[0].lat), parseFloat(results[0].lon), address);
                } else {
                    setCustomerPoint(defaultCenter[0], defaultCenter[1], 'Điểm giao (ước lượng)');
                }
            })
            .catch(() => setCustomerPoint(defaultCenter[0], defaultCenter[1], 'Điểm giao (ước lượng)'));
    }

    // Khoảng cách đường chim bay (mét) giữa hai tọa độ.
    function distanceMeters(a, b) {
        const rad = d => d * Math.PI / 180, R = 6371000;
        const dLat = rad(b[0] - a[0]), dLng = rad(b[1] - a[1]);
        const h = Math.sin(dLat / 2) ** 2 + Math.cos(rad(a[0])) * Math.cos(rad(b[0])) * Math.sin(dLng / 2) ** 2;
        return 2 * R * Math.asin(Math.sqrt(h));
    }

    const ARRIVING_METERS = 150;
    let arrivedNotified = false;

    window.MocDeliveryMap = {
        updateShipper(lat, lng) {
            if (typeof lat !== 'number' || typeof lng !== 'number') return;
            const pos = [lat, lng];
            if (!shipperMarker) {
                shipperMarker = L.marker(pos, { icon: shipperIcon }).addTo(map).bindPopup('Vị trí Shipper hiện tại');
            } else {
                shipperMarker.setLatLng(pos);
            }
            if (customerLatLng) {
                updateRoute();
            } else {
                map.setView(pos, 15);
            }
            if (statusEl) {
                const now = new Date().toLocaleTimeString('vi-VN');
                if (customerLatLng) {
                    const meters = distanceMeters(pos, customerLatLng);
                    const away = meters >= 1000 ? `${(meters / 1000).toFixed(1)} km` : `${Math.round(meters)} m`;
                    if (meters <= ARRIVING_METERS) {
                        statusEl.textContent = `🛵 Shipper sắp đến nơi (còn ${away}) · hãy chuẩn bị nhận món · ${now}`;
                        if (!arrivedNotified) {
                            arrivedNotified = true;
                            if (navigator.vibrate) navigator.vibrate([200, 100, 200]);
                            document.dispatchEvent(new CustomEvent('moc:shipper-arriving', { detail: { meters } }));
                        }
                    } else {
                        const minutes = Math.max(1, Math.round(meters / 1000 / 20 * 60)); // ước tính ~20 km/h trong nội thành
                        statusEl.textContent = `Shipper cách bạn khoảng ${away} · dự kiến ~${minutes} phút · cập nhật ${now}`;
                    }
                } else {
                    statusEl.textContent = `Shipper đang di chuyển · cập nhật ${now}`;
                }
            }
        }
    };
})();

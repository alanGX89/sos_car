const router = require('express').Router();
const { PrismaClient } = require('@prisma/client');
const { authMiddleware } = require('../middleware/auth');

const prisma = new PrismaClient();
router.use(authMiddleware);

// ── POST /api/requests — cliente crea solicitud de auxilio ────────────────────
router.post('/', async (req, res) => {
  try {
    if (req.user.role !== 'client')
      return res.status(403).json({ error: 'Solo clientes pueden crear solicitudes' });

    const {
      mechanic_id, service_id, description,
      address, latitude, longitude, agreed_price,
      vehicle_type, license_plate, vehicle_brand, vehicle_model, vehicle_year,
      problem_type, is_emergency,
    } = req.body;

    const request = await prisma.serviceRequest.create({
      data: {
        clientId:      req.user.id,
        mechanicId:    mechanic_id || null,
        serviceId:     service_id || null,
        description,
        address,
        latitude:      latitude  ? parseFloat(latitude)  : null,
        longitude:     longitude ? parseFloat(longitude) : null,
        agreedPrice:   agreed_price ? parseFloat(agreed_price) : null,
        vehicleType:   vehicle_type || null,
        licensePlate:  license_plate || null,
        vehicleBrand:  vehicle_brand || null,
        vehicleModel:  vehicle_model || null,
        vehicleYear:   vehicle_year || null,
        problemType:   problem_type || null,
        isEmergency:   is_emergency === true || is_emergency === 'true',
      },
    });
    res.status(201).json(request);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── GET /api/requests/my ──────────────────────────────────────────────────────
router.get('/my', async (req, res) => {
  try {
    const where = req.user.role === 'client'
      ? { clientId:   req.user.id }
      : { mechanicId: req.user.id };

    const requests = await prisma.serviceRequest.findMany({
      where,
      orderBy: { createdAt: 'desc' },
      include: {
        client:   { select: { id: true, fullName: true, phone: true } },
        mechanic: { select: { id: true, fullName: true, phone: true, profileImageUrl: true, rating: true } },
      },
    });
    res.json(requests);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── PUT /api/requests/:id/accept — mecánico acepta ───────────────────────────
router.put('/:id/accept', async (req, res) => {
  try {
    if (req.user.role !== 'mechanic')
      return res.status(403).json({ error: 'Solo mecánicos pueden aceptar' });

    const updated = await prisma.serviceRequest.update({
      where: { id: req.params.id },
      data: { status: 'accepted', mechanicId: req.user.id, acceptedAt: new Date() },
    });
    res.json(updated);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── PUT /api/requests/:id/on-way — mecánico en camino ────────────────────────
router.put('/:id/on-way', async (req, res) => {
  try {
    if (req.user.role !== 'mechanic')
      return res.status(403).json({ error: 'Solo mecánicos pueden actualizar estado' });

    const updated = await prisma.serviceRequest.update({
      where: { id: req.params.id },
      data: { status: 'on_the_way' },
    });
    res.json(updated);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── PUT /api/requests/:id/arrived — mecánico llegó ───────────────────────────
router.put('/:id/arrived', async (req, res) => {
  try {
    if (req.user.role !== 'mechanic')
      return res.status(403).json({ error: 'Solo mecánicos pueden actualizar estado' });

    const updated = await prisma.serviceRequest.update({
      where: { id: req.params.id },
      data: { status: 'arrived', arrivedAt: new Date() },
    });
    res.json(updated);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── PUT /api/requests/:id/complete ───────────────────────────────────────────
router.put('/:id/complete', async (req, res) => {
  try {
    const updated = await prisma.serviceRequest.update({
      where: { id: req.params.id },
      data: { status: 'completed', completedAt: new Date() },
    });
    if (updated.mechanicId) {
      await prisma.mechanic.update({
        where: { id: updated.mechanicId },
        data: { jobsCompleted: { increment: 1 }, totalServices: { increment: 1 } },
      });
    }
    res.json(updated);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── PUT /api/requests/:id/cancel ──────────────────────────────────────────────
router.put('/:id/cancel', async (req, res) => {
  try {
    const updated = await prisma.serviceRequest.update({
      where: { id: req.params.id },
      data: { status: 'cancelled' },
    });
    res.json(updated);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

// ── POST /api/requests/:id/review — cliente califica ─────────────────────────
router.post('/:id/review', async (req, res) => {
  try {
    if (req.user.role !== 'client')
      return res.status(403).json({ error: 'Solo clientes pueden calificar' });

    const { rating, review } = req.body;
    if (!rating || rating < 1 || rating > 5)
      return res.status(400).json({ error: 'Rating debe ser entre 1 y 5' });

    const updated = await prisma.serviceRequest.update({
      where: { id: req.params.id },
      data: { rating: parseInt(rating), review },
    });

    if (updated.mechanicId) {
      const avg = await prisma.serviceRequest.aggregate({
        where: { mechanicId: updated.mechanicId, rating: { not: null } },
        _avg: { rating: true },
      });
      await prisma.mechanic.update({
        where: { id: updated.mechanicId },
        data: { rating: avg._avg.rating || 0 },
      });
    }
    res.json(updated);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;

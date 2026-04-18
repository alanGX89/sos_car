const router = require('express').Router();
const { PrismaClient } = require('@prisma/client');
const { authMiddleware } = require('../middleware/auth');

const prisma = new PrismaClient();
router.use(authMiddleware);

// ── GET /api/clients/me ───────────────────────────────────────────────────────
router.get('/me', async (req, res) => {
  try {
    if (req.user.role !== 'client')
      return res.status(403).json({ error: 'Solo clientes' });

    const client = await prisma.client.findUnique({
      where: { id: req.user.id },
      select: { id: true, fullName: true, email: true, phone: true, city: true, address: true },
    });
    res.json(client);
  } catch (err) {
    res.status(500).json({ error: err.message });
  }
});

module.exports = router;

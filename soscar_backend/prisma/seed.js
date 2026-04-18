const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');

const prisma = new PrismaClient();

async function main() {
  // Admin por defecto
  const adminHash = await bcrypt.hash('admin123', 10);
  await prisma.admin.upsert({
    where: { email: 'admin@soscar.bo' },
    update: {},
    create: {
      name: 'Super Admin',
      email: 'admin@soscar.bo',
      passwordHash: adminHash,
      role: 'superadmin',
    },
  });
  console.log('✅ Admin creado: admin@soscar.bo / admin123');

  // Cliente de prueba
  const clientHash = await bcrypt.hash('cliente123', 10);
  await prisma.client.upsert({
    where: { email: 'cliente@test.bo' },
    update: {},
    create: {
      fullName: 'Juan Pérez',
      email: 'cliente@test.bo',
      phone: '77712345',
      city: 'Santa Cruz',
      passwordHash: clientHash,
    },
  });
  console.log('✅ Cliente de prueba: cliente@test.bo / cliente123');

  // Mecánico de prueba (aprobado)
  const mechHash = await bcrypt.hash('mecanico123', 10);
  const mechanic = await prisma.mechanic.upsert({
    where: { email: 'mecanico@test.bo' },
    update: {},
    create: {
      fullName: 'Carlos Rojas',
      email: 'mecanico@test.bo',
      phone: '79954321',
      city: 'Santa Cruz',
      ciNumber: '1234567',
      experienceYears: '8',
      bio: 'Mecánico especialista en motor y frenos con 8 años de experiencia.',
      hourlyRate: 80,
      workRadiusKm: 20,
      isVerified: true,
      isAvailable: true,
      verificationStatus: 'approved',
      rating: 4.8,
      jobsCompleted: 142,
      passwordHash: mechHash,
    },
  });

  // Especialidades del mecánico de prueba
  await prisma.mechanicSpecialty.createMany({
    data: [
      { mechanicId: mechanic.id, specialtyId: 'motor' },
      { mechanicId: mechanic.id, specialtyId: 'frenos' },
      { mechanicId: mechanic.id, specialtyId: 'diagnostico' },
    ],
    skipDuplicates: true,
  });
  console.log('✅ Mecánico de prueba: mecanico@test.bo / mecanico123');

  console.log('\n🚗 Seed SOS Car completado.');
}

main()
  .catch(console.error)
  .finally(() => prisma.$disconnect());

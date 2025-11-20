import { config } from 'dotenv'
import { readFileSync } from 'fs'
import { resolve } from 'path'
import { Client } from 'pg'

config({ quiet: true })

async function applyMigration() {
  const client = new Client({
    connectionString: process.env.DATABASE_URL
  })

  try {
    await client.connect()

    const migrationSQL = readFileSync(
      resolve(__dirname, '../src/lib/drizzle/0000_add_uuidv7.sql'),
      'utf-8'
    )

    console.log('Applying UUIDv7 migration...')
    await client.query(migrationSQL)
    console.log('✓ UUIDv7 function created successfully!')
  } catch (error) {
    console.error('Error applying migration:', error)
    process.exit(1)
  } finally {
    await client.end()
  }
}

applyMigration()

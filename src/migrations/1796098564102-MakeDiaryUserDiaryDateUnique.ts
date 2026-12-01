import { MigrationInterface, QueryRunner } from 'typeorm';

export class MakeDiaryUserDiaryDateUnique1796098564102 implements MigrationInterface {
  name = 'MakeDiaryUserDiaryDateUnique1796098564102';

  public async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      `DROP INDEX "public"."IDX_diaries_user_diary_date"`,
    );
    await queryRunner.query(
      `CREATE UNIQUE INDEX "IDX_diaries_user_diary_date" ON "diaries"  ("userId", "diaryDate") `,
    );
  }

  public async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      `DROP INDEX "public"."IDX_diaries_user_diary_date"`,
    );
    await queryRunner.query(
      `CREATE INDEX "IDX_diaries_user_diary_date" ON "diaries" USING btree ("userId", "diaryDate") `,
    );
  }
}

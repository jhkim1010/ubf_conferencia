-- 086: 도착하는 사람을 누가 마중하고, 어느 숙소에 묵게 하는가
--
-- 배차 명부(014 transport_runs)는 밴·기사·정원을 다 갖춘 뒤에야 쓸 수 있다.
-- 실제로는 "공항에 누가 나가고, 그날 밤 어디서 재우나" 두 가지를 담당자가
-- 사람마다 적어 두면 충분했고, 그것을 적을 곳이 없었다.
--
-- 둘 다 담당자가 적는 자유 글이다. 마중은 사람 이름(여럿일 수 있다),
-- 숙소는 호텔 이름·누구네 집·수양회 숙소 등 정해진 목록이 없다.
ALTER TABLE registrations
  ADD COLUMN IF NOT EXISTS arrival_pickup_by TEXT,
  ADD COLUMN IF NOT EXISTS arrival_lodging TEXT;

COMMENT ON COLUMN registrations.arrival_pickup_by IS
  '도착할 때 공항에 마중 나갈 사람(담당자가 적는다).';
COMMENT ON COLUMN registrations.arrival_lodging IS
  '도착한 날 묵을 숙소(담당자가 적는다).';

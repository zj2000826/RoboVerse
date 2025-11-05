## run nvidia-smi to check available GPUs
export CUDA_VISIBLE_DEVICES=0

## Parameters
random_level=0          # 0: No randomization 1: Randomize visual material 2: Randomize camera pose 3: Randomize object reflection and lighting
num_envs=1              # Number of parallel environments
demo_start_idx=0        # Index of the first demo to collect
max_demo_idx=3000       # Maximum index of demos to collect
sim_set=mujoco
cust_name=noDR
retry_num=3
custom_save_dir=roboverse_custom_save_dir_test

obs_space=joint_pos
act_space=joint_pos
delta_ee=0              # Delta control
extra="obs:${obs_space}_act:${act_space}"
if [ "${delta_ee}" = 1 ]; then
  extra="${extra}_delta"
fi

## Task list
tasks=(
  libero.pick_alphabet_soup
  libero.pick_bbq_sauce
  libero.pick_butter
  libero.pick_chocolate_pudding
  libero.pick_cream_cheese
  libero.pick_ketchup
  libero.pick_milk
  libero.pick_orange_juice
  libero.pick_salad_dressing
  libero.pick_tomato_sauce
)

## Main loop
for task_name_set in "${tasks[@]}"; do
  echo "=============================================="
  echo "Running task: ${task_name_set}"
  echo "=============================================="

  ## Collecting demonstration data
  python ./scripts/advanced/collect_demo.py \
  --sim=${sim_set} \
  --task=${task_name_set} \
  --num_envs=${num_envs} \
  --run_all \
  --no-run_failed \
  --no-run_unfinished \
  --headless \
  --demo_start_idx=${demo_start_idx} \
  --max_demo_idx=${max_demo_idx} \
  --retry_num=${retry_num} \
  --cust_name=${cust_name} \
  #--enable_randomization

  ## Convert demonstration data
  python ./roboverse_learn/il/data2zarr_dp.py \
  --task_name ${task_name_set}FrankaL${random_level}_${extra} \
  --expert_data_num 100 \
  --metadata_dir ./roboverse_demo/demo_${sim_set}/${task_name_set}-${cust_name}/robot-franka \
  --action_space ${act_space} \
  --observation_space ${obs_space}

  echo "✅ Finished ${task_name_set}"
  echo ""
done